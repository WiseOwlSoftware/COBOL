#!/usr/bin/env python3
"""commit_model.py: the executable model of transactions on plain files by deferred changes, and of one COMMIT over several
files (design: transactions on plain files by deferred changes; "design 7" below is section 7 of that text).

    python scripts/models/commit_model.py --self-test      # every scenario, every mutation, the known limits (about a minute)
    python scripts/models/commit_model.py --deep           # larger budgets of faults and events (run once)
    python scripts/models/commit_model.py --scenario NAME  # one scenario; --list names them
    python scripts/models/commit_model.py --mutation NAME  # one mutation over the scenarios that must catch it
    python scripts/models/commit_model.py --costs          # the operations and syncs of a COMMIT, counted

WHAT IT DOES. It is a search of states, not a list of runs. A STATE is everything that outlives an operation: each file's
durable cells, its cached cells and the writes between the two, the names and which of them are durable, the logs, the decide
file, the host's locks, who lives, and the oracle. From a state it runs every enabled ACTION (the next statement of run unit
A, an entry step, a statement of a program outside any transaction, another tool) once without a fault and then, for every
host operation of the action, once with each fault there: the process DIES, the operation is REFUSED, the POWER fails (every
choice of the writes and names that were not synced, see "Bounds"); and once with each other actor's event run there. The
states that result are searched in turn; one seen before is not searched again. In every state a fault-free entry step on every
name is run on a copy, and the invariants are asked. So a second death inside the entry step that repairs a first one, and
another program's record between the two, are ordinary paths of the search.

THE INVARIANTS (design 9)
  I1  no byte of an undecided transaction is ever in a data file (asked at every write);
  I2  a record whose WRITE or REWRITE answered '00' outside a transaction is in the file exactly once, as it was written;
  I3  after the entry step on every participant a decided transaction is in all of them, once, and an undecided one in none,
      and nothing else of a transaction is left there (no reserved space, no part of a record);
  I4  a file another tool put at the path is never written, cut or removed (asked at every operation);
  I5  the entry step run again changes nothing; killed anywhere and run again, it ends in a state that holds I1 to I6;
  I6  each transaction's appended records are in its order and no two writers' records overlap;
  L   the order of the locks has no cycle, no lock is waited for that nobody will give back, and another's entry step leaves
      a live transaction's log and file alone.

THE CELLS. A record is two cells: first and last byte of a fixed-length record, or a character and the line end. Two cells are
enough to tear a record and to shift everything behind a tear. '0' is a byte of zeros, '#...' the tag of a reservation.

BOUNDS. One run unit A with up to two transactions of up to three changes in up to two plain files and up to two keyed files;
a second transaction B; programs outside a transaction (by a handle that was open before, or by another name); one entry step
beside another; tools. Faults and events per scenario: two and one or two in the routine run, three and two in --deep, in any
order and at any operation. The power failure tries every subset of a file's unsynced writes when there are at most six, else all, none, every
prefix, every single loss and every single survivor; for names, every point of each name's own history; across files the
product, or every pair of files against all kept and all lost where the product passes 4,096. A write is atomic (the appends are
made of one-cell writes, so a kill inside a write is a kill between two), but the write that extends a file may leave its
length without its bytes (zeros). A keyed store is one value with the crash guarantee its own design gives it. A unit of the log
that is lost ends the log there. NOT in the model: locks that outlive their process or go before it does, a host without the
append byte, tools that write into a file while an apply holds its end, the readers' view of a half-finished apply.
"""
from __future__ import annotations

import argparse
import itertools
import multiprocessing
import sys
import time
from collections import Counter
from pathlib import Path
sys.path.append(str(Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

ZERO, NL = "0", "\n"
MUT: frozenset = frozenset()      # the mutations in force
RULE = "reserve"                  # the rule for appended records: reserve, or the two of the design's first text (search, continue)
KIND = "fixed"                    # fixed | line
EDGES: set = set()                # (class of a lock held, class of a lock waited for)
CUR: "Scenario" = None            # the scenario being searched


class Violation(Exception):
    pass


class Died(Exception):
    pass


class Power(Exception):
    pass


class Refused(Exception):
    pass


class Blocked(Exception):
    """The actor waits for a lock a live process holds: it runs after the holder, which is another path of the search."""


# ----------------------------------------------------------------------------------------------------------------------
# The controller of one run: which operation is faulted, or at which one another actor's event runs
# ----------------------------------------------------------------------------------------------------------------------
class Ctl:
    __slots__ = ("n", "at", "kind", "event", "off", "log")

    def __init__(self, at=0, kind=None, event=None, off=False):
        self.n, self.at, self.kind, self.event, self.off, self.log = 0, at, kind, event, off, None


CTL = Ctl()


def tick(w, what):
    c = CTL
    if c.off:
        return
    c.n += 1
    if c.log is not None:
        c.log.append(what)
    if c.n != c.at:
        return
    if c.kind == "die":
        raise Died()
    if c.kind == "power":
        raise Power()
    if c.kind == "refuse":
        raise Refused()
    saved = w.snap()
    c.off = True
    try:
        c.event(w)
    except Blocked:
        w.restore(saved)
    finally:
        c.off = False


# ----------------------------------------------------------------------------------------------------------------------
# The world
# ----------------------------------------------------------------------------------------------------------------------
def overlay(cells, op):
    """A data file's cells after one operation: ('l', length) or ('w', offset, cells, tag)."""
    if op[0] == "l":
        return cells[:op[1]] if op[1] <= len(cells) else cells + (ZERO,) * (op[1] - len(cells))
    off, new = op[1], op[2]
    if off > len(cells):
        cells = cells + (ZERO,) * (off - len(cells))
    return cells[:off] + new + cells[off + len(new):]


HOLE = ("HOLE",)


def overlay_units(units, op):
    """A log's units after one operation: ('c', count) or ('a', index, unit)."""
    if op[0] == "c":
        return units[:op[1]]
    i = op[1]
    if i > len(units):
        units = units + (HOLE,) * (i - len(units))
    return units[:i] + (op[2],) + units[i + 1:]


def dirof(path):
    return path.rsplit("/", 1)[0] if "/" in path else "."


FIELDS = ("ino", "names", "dnames", "np", "locks", "hnd", "tx", "ch", "out", "rew", "exc", "A", "nuid", "flags", "bud")


class World:
    """ino: uid -> (type, number, birth, durable, pending, cache, maker); type d(ata), u(nits), v(alue: a keyed store), D(irectory).
    names, dnames: the names in the cache and on the medium, np the changes between them in their order. hnd: the open handles
    of programs outside a transaction. The rest is the oracle: tx the state of each transaction (open, maybe, yes, none), ch what
    each did and the files it meant, out the records others appended, rew the REWRITEs in their order, exc cells another program
    lost in a power failure. Values are immutable, so a copy is a few dict copies."""
    __slots__ = FIELDS

    def __init__(self):
        self.ino, self.names, self.dnames, self.np = {}, {}, {}, ()
        self.locks, self.hnd = {}, ()
        self.tx, self.ch, self.out, self.rew, self.exc = {}, {}, {}, (), {}
        self.A, self.nuid, self.flags, self.bud = None, 1, frozenset(), ()

    def snap(self):
        return tuple([v.copy() if isinstance(v, dict) else v for v in [getattr(self, f) for f in FIELDS]])

    def restore(self, s):
        for f, v in zip(FIELDS, s):
            setattr(self, f, v.copy() if isinstance(v, dict) else v)

    def clone(self):
        w = World.__new__(World)
        for f in FIELDS:
            v = getattr(self, f)
            setattr(w, f, v.copy() if isinstance(v, dict) else v)
        return w

    def key(self):
        return tuple([tuple(sorted(v.items())) if isinstance(v, dict) else v for v in [getattr(self, f) for f in FIELDS]])

    # --- operations on the medium
    def cells(self, uid):
        return self.ino[uid][5]

    def new(self, typ, maker, number=None, content=None):
        """A new file; with content: another tool's or the user's, durable at once."""
        uid = self.nuid
        self.nuid += 1
        c = content if content is not None else (() if typ in "du" else None)
        self.ino[uid] = (typ, uid if number is None else number, uid, c, (), c, maker)
        return uid

    def op(self, uid, op):
        t, n, b, dur, pend, cache, m = self.ino[uid]
        cache = overlay(cache, op) if t == "d" else overlay_units(cache, op) if t == "u" else op[1]
        self.ino[uid] = (t, n, b, dur, pend + (op,), cache, m)

    def flush(self, uid):
        t, n, b, _, _, cache, m = self.ino[uid]
        self.ino[uid] = (t, n, b, cache, (), cache, m)

    def link(self, path, uid, durable=False):
        for names in (self.names, self.dnames) if durable else (self.names,):
            if uid is None:
                names.pop(path, None)
            else:
                names[path] = uid
        self.np = tuple(x for x in self.np if x[0] != path) if durable else self.np + ((path, uid),)

    def flushdir(self, d):
        keep = []
        for path, uid in self.np:
            if dirof(path) != d:
                keep.append((path, uid))
            elif uid is None:
                self.dnames.pop(path, None)
            else:
                self.dnames[path] = uid
        self.np = tuple(keep)

    def durable_name(self, path):
        return path in self.names and self.dnames.get(path) == self.names[path] and not any(x[0] == path for x in self.np)

    def listdir(self, d):
        return sorted(p for p in self.names if p != d and dirof(p) == d)

    # --- locks
    def lock(self, name, who, bounded=False):
        """Ask and wait; bounded: give up after a while, so it is no part of the order."""
        h = self.locks.get(name)
        if h == who:
            return
        if bounded:
            if h is not None:
                raise Blocked()
            self.locks[name] = who
            return
        for held, by_ in self.locks.items():
            if by_ == who:
                EDGES.add((held.split(":")[0], name.split(":")[0]))
        if h is not None:
            raise Blocked()
        self.locks[name] = who

    def unlock(self, name, who):
        if self.locks.get(name) == who:
            del self.locks[name]

    def kill(self, who):
        """The process is gone: its locks and handles are free, what it wrote stays in the cache."""
        self.locks = {n: h for n, h in self.locks.items() if h != who}
        self.hnd = tuple(x for x in self.hnd if x[0] != who)
        for tid, st in list(self.tx.items()):
            if st == "open" and tid[0] == who.lower():
                self.tx[tid] = "none"
        if who == "A":
            self.A = None


# --- the operations every step of the protocol goes through ----------------------------------------------------------
def guard(w, uid, tid):
    """I1 and I4 at the moment of the change."""
    if w.tx.get(tid) in ("open", "none"):
        raise Violation(f"I1: a byte of the undecided transaction {tid} goes into a data file")
    if w.ino[uid][6] == "tool" and uid not in w.ch[tid]["home"]:
        raise Violation("I4: a file another tool put at the path is written or cut")


def p_write(w, uid, off, cells, tid, tag=""):
    tick(w, "write data")
    guard(w, uid, tid)
    w.op(uid, ("w", off, cells, tag))


def p_len(w, uid, n, tid):
    tick(w, "setlen data")
    guard(w, uid, tid)
    w.op(uid, ("l", n))
    w.exc[uid] = tuple(i for i in w.exc.get(uid, ()) if i < n)


def p_sync(w, uid, what):
    tick(w, "sync " + what)
    w.flush(uid)


def p_unit(w, uid, unit):
    tick(w, "write log " + unit[0])
    w.op(uid, ("a", len(w.ino[uid][5]), unit))


def p_cutlog(w, uid, n):
    tick(w, "setlen log")
    w.op(uid, ("c", n))


def p_val(w, uid, v):
    """v: the new value, or what makes it from the present one (the store's mutex makes the two one step)."""
    tick(w, "write store")
    w.op(uid, ("s", v(w.cells(uid)) if callable(v) else v))


class Missing(Exception):
    """The directory the file was to be made in is gone."""


def p_create(w, path, typ, maker):
    tick(w, "create " + path)
    if dirof(path) != "." and dirof(path) not in w.names:
        raise Missing()
    uid = w.new(typ, maker)
    w.link(path, uid)
    return uid


def p_remove(w, path, tid=None, only=None):
    """only: the file that is meant; another one that came to the path meanwhile stays (the look and the removal are one step here:
    what a host needs for that is said in the design). A directory goes only when it is empty."""
    tick(w, "remove " + path)
    uid = w.names.get(path)
    if uid is None or (only is not None and uid != only and "no-identity-check" not in MUT) or (w.ino[uid][0] == "D" and w.listdir(path)):
        return
    if w.ino[uid][6] == "tool" and (tid is None or uid not in w.ch[tid]["home"]):
        raise Violation("I4: a file another tool put at the path is removed")
    w.link(path, None)


def p_syncdir(w, d):
    tick(w, "syncdir " + ("of the lock directory" if d.startswith("D:") else "of the file"))
    w.flushdir(d)


# ----------------------------------------------------------------------------------------------------------------------
# Records and cells
# ----------------------------------------------------------------------------------------------------------------------
def rec(token):
    if KIND == "line":
        return (token, NL) if token else (NL,)
    return (ZERO, ZERO) if token == "Z" else (token + "<", token + ">")


def lead_for(cells):
    """The line end that a line sequential file ending in an open line is owed before a record follows."""
    return (NL,) if KIND == "line" and cells and cells[-1] != NL else ()


def show(cells):
    return " ".join("\\n" if c == NL else c for c in cells)


def tokens_of(cells, excused=()):
    """The records of the file; a Violation for a cell that belongs to none. excused: cells another program lost itself."""
    out = []
    if KIND == "line":
        cur, lost = "", False
        for i, c in enumerate(cells):
            if c == NL and i in excused:
                continue
            if c == NL:
                if cur or not lost:                              # a line of nothing but another's lost cells is no record
                    out.append(cur)
                cur, lost = "", False
            elif c == ZERO or c[0] == "#":
                if i not in excused:
                    raise Violation(f"I3: reserved space is left in the file: {show(cells)}")
                lost = True
            else:
                cur += c
        return out + [cur] if cur else out
    i = 0
    while i < len(cells):
        a, b = cells[i], cells[i + 1] if i + 1 < len(cells) else ""
        if i in excused and a == ZERO:
            i += 1
            continue
        if a == ZERO and b == ZERO:
            out.append("Z")
        elif a[-1] == "<" and b == a[:-1] + ">":
            out.append(a[:-1])
        else:
            raise Violation(f"I3: not a record at cell {i}: {show(cells)}")
        i += 2
    return out


def slot_off(slot):
    return slot * 2


# ----------------------------------------------------------------------------------------------------------------------
# The log: units as design 3.1 has them, and those this model added (S, X, V, O, Z)
# ----------------------------------------------------------------------------------------------------------------------
class Section:
    """The last transaction in a log, as a reader finds it: H begins one, and a log serves the transactions of its run unit one
    after another. T and D void what stands before them."""
    __slots__ = ("H", "N", "T", "D", "P", "S", "X", "V", "Z", "A", "W", "O", "at_P")

    def __init__(self, units):
        self.H = None
        self.begin(None)
        for i, u in enumerate(units):
            k = u[0]
            if k == "H":
                self.begin(u)
            elif k == "N":
                self.N = u[1]
            elif k in "TD":
                self.T, self.D, self.A, self.W = (u, None, [], {}) if k == "T" else (None, u, [], {})
            elif k == "A":
                self.A.append(u[1])
            elif k == "W":
                self.W[u[1]] = (self.W[u[1]][0] if u[1] in self.W else u[2], u[3])
            elif k == "P":
                self.P, self.at_P = u, i
            elif k == "S":
                self.S, self.X, self.V = u, False, False
            elif k == "O":
                self.O.append(u[2])
            else:
                setattr(self, k, True)                           # X, V, Z

    def begin(self, h):
        self.H, self.N, self.T, self.D, self.P, self.S = h, None, None, None, None, None
        self.X = self.V = self.Z = False
        self.A, self.W, self.O = [], {}, []

    @property
    def tid(self):
        return self.H[1]

    def list(self):
        """What goes to the end of the file: the transaction's records, then those of others that stood behind replaced content."""
        return self.A + self.O


def section(w, lg):
    return Section(w.ino[lg][5])


def ident(w, uid):
    """What the host tells of a file: its number and its birth. A number alone is given again to the next file."""
    return (w.ino[uid][1],) if "identity-by-number" in MUT else w.ino[uid][1:3]


def app(uid):
    return f"append:{uid}"


# ----------------------------------------------------------------------------------------------------------------------
# The appended records (design 7 step 6, `A`): reserve the space, then complete it in place
# ----------------------------------------------------------------------------------------------------------------------
def tag_of(body, tid, n):
    """The bytes that make the reserved space: random ones and the true last byte, so that a writer behind them sees an ended line."""
    return (f"#{tid}.{n}", body[-1]) if len(body) > 1 else body


def body_of(s, sec):
    return s[2] + tuple([b for r in sec.list() for b in r])


def measure(w, uid, lg, sec):
    """Write the unit S: where the space will be, what precedes the first record, how long it is, the tag's number. The append
    byte is held, and stays held until the space is made."""
    c = w.cells(uid)
    lead = lead_for(c) if sec.list() else ()
    s = ("S", len(c), lead, len(lead) + sum(map(len, sec.list())), sum(1 for u in w.ino[lg][5] if u[0] == "S"))
    p_unit(w, lg, s)


def is_made(c, sec, s, body, tag):
    """Whether the space S names was made in this file: the question on which everything rests."""
    end = s[1] + s[3]
    whole = len(c) >= end
    if whole and len(tag) == 2 and c[end - 2] == tag[0]:
        return True                                              # the tag is there
    if sec.V:
        return False                                             # it was given back, and the tag with it
    if sec.X and "ignore-X" not in MUT:
        return True                                              # X is written once the space is durable
    space = c[s[1]:end]
    if whole and all(b == ZERO for b in space):
        return True                                              # the length was saved and the tag was not
    if whole and len(tag) == 1 and space == body:
        return True                                              # a list of one byte has no room for a tag
    return whole and bool(MUT & {"X-not-synced", "ignore-X"}) and all(b in (ZERO, m) for b, m in zip(space, body))


def bring(w, who, uid, lg, fresh):
    """Bring the list to the end of the file: the owner's COMMIT, its later attempts and the entry step alike. fresh: S was
    measured under the hold of the append byte that still stands. The append byte is held."""
    sec = section(w, lg)
    tid, s = sec.tid, sec.S
    made = False
    if s is not None and not fresh:
        body = body_of(s, sec)
        made = not body or is_made(w.cells(uid), sec, s, body, tag_of(body, tid, s[4]))
    if s is None or not (made or fresh):
        if sec.T is None and "before-not-synced" not in MUT:
            p_sync(w, uid, "data (what stands before)")
        measure(w, uid, lg, sec)
        if "S-not-synced" not in MUT:
            p_sync(w, lg, "log S")
        sec = section(w, lg)
        s = sec.S
    body = body_of(s, sec)
    if not body:
        return
    end, tag = s[1] + s[3], tag_of(body, tid, s[4])
    try:
        if not made:
            if "no-space" not in MUT:
                p_write(w, uid, end - len(tag), tag, tid, "R")
        if not made or not sec.X or sec.V:
            if "space-not-synced" not in MUT:
                p_sync(w, uid, "data (space)")
            p_unit(w, lg, ("X",))
            if "X-not-synced" not in MUT:
                p_sync(w, lg, "log X")
        fill(w, uid, s, sec, body, tag)
    except Refused:
        c = w.cells(uid)
        if (not made or "give-back-late" in MUT) and len(c) == end and len(tag) == 2 and c[end - 2] == tag[0]:
            try:                                                 # this call made the space, under a hold that still stands, and it is whole: give it back
                if "give-back-untold" not in MUT:
                    p_unit(w, lg, ("V",))
                    p_sync(w, lg, "log V")
                p_len(w, uid, s[1], tid)
            except Refused:
                pass
        raise


def fill(w, uid, s, sec, body, tag):
    """Complete the space in place, front to back, the tag last. A record that another program changed there since is left, and
    space that somebody cut off since is not made again."""
    slots, at = [], s[1]
    for r in ([s[2]] if s[2] else []) + sec.list():
        slots.append((at, r))
        at += len(r)
    c = w.cells(uid)
    todo = []
    for at, r in slots:
        have = c[at:at + len(r)]
        if have == r or len(have) < len(r):
            continue
        if "overwrite-changed" not in MUT and any(b != m and b != ZERO and b != tag[0] for b, m in zip(have, r)):
            continue
        todo += [(at + i, b) for i, b in enumerate(r) if have[i] != b]
    for off, b in todo:
        p_write(w, uid, off, (b,), sec.tid)


# --- the two rules of the design's first text, kept to show what they do ----------------------------------------------
def bring_by_search(w, uid, lg, live):
    """search: look for the longest run of the list at the end of the file, cut a torn last record, append the rest.
    continue: S (the offset) is synced before the first byte, and the redo continues from there."""
    sec = section(w, lg)
    tid, recs, k, e = sec.tid, sec.list(), 0, 0
    c = w.cells(uid)
    if live:
        if RULE == "continue":
            p_unit(w, lg, ("S", len(c), (), 0, 0))
            p_sync(w, lg, "log S")
    else:
        def run_at(p):
            j = 0
            while j < len(recs) and c[p:p + len(recs[j])] == recs[j]:
                p += len(recs[j])
                j += 1
            return j, p
        if RULE == "continue":
            k, e = run_at(sec.S[1]) if sec.S else (0, len(c))
        else:
            starts = range(max(0, len(c) - sum(map(len, recs)) - 4), len(c))
            k, e = max((run_at(p) for p in starts), default=(0, len(c)))
            if k == 0:
                e = next((len(c) - n for n in range(1, len(recs[0])) if c[-n:] == recs[0][:n]), len(c)) if recs else len(c)
        rest = c[e:]
        if k < len(recs) and rest and len(rest) < len(recs[k]) and recs[k][:len(rest)] == rest:
            p_len(w, uid, e, tid)
    for r in recs[k:]:
        for b in r:
            p_write(w, uid, len(w.cells(uid)), (b,), tid)


# ----------------------------------------------------------------------------------------------------------------------
# One file's apply (design 6 step 4 and 7 step 6: one routine for the first time and for every later one)
# ----------------------------------------------------------------------------------------------------------------------
def apply_plain(w, who, path, uid, lg, fresh=False, live=False):
    """Returns 'left' when another program changed what the transaction replaces and nobody can tell what is right: it is told."""
    sec = section(w, lg)
    tid = sec.tid
    if sec.D is not None:
        p_remove(w, path, tid, only=uid)
        if "remove-not-synced" not in MUT:
            p_syncdir(w, dirof(path))
        return "ok"
    if sec.T is not None or sec.list():
        w.lock(app(uid), who)
        try:
            if sec.T is not None and sec.S is None:
                c, old = w.cells(uid), sec.T[1]
                if old and len(c) >= len(old):
                    if c[:2] != old[:2] and c[len(old) - 2:len(old)] != old[-2:]:
                        return "left"
                    known = len(old) + sum(map(len, sec.O))
                    if len(c) > known and "cut-others" not in MUT:   # records of others behind the old content join the list
                        p_sync(w, uid, "data (others')")         # O says what the file holds: it must hold it
                        p_unit(w, lg, ("O", known, c[known:]))
                        p_sync(w, lg, "log O")
                        if any(i >= known for i in w.exc.get(uid, ())):
                            w.flags |= {"lost:Z"}                # the oracle: zeros another program lost are taken along
                        w.out[uid] = tuple((t, -1, n) if o >= known else (t, o, n) for t, o, n in w.out.get(uid, ()))   # the oracle: the log keeps them now
                    p_len(w, uid, 0, tid)
                if "cut-not-synced" not in MUT:
                    p_sync(w, uid, "data (cut)")
            if RULE == "reserve":
                bring(w, who, uid, lg, fresh)                    # with T: S follows the durable cut, so S says that the cut is made
            else:
                bring_by_search(w, uid, lg, live)
        finally:
            w.unlock(app(uid), who)
    for slot, (before, after) in sorted(sec.W.items()):
        off = slot_off(slot)
        lock = f"rec:{uid}:{slot}"
        if "rewrite-unlocked" not in MUT:                        # the owner has it; the entry step asks for it, so that the look and the write are one
            w.lock(lock, who, bounded=True)
        have = w.cells(uid)[off:off + 2]
        if have == before or (have != after and "rewrite-blindly" in MUT):
            p_write(w, uid, off, after, tid, "W")
        if not live:
            w.unlock(lock, who)
    if "data-not-synced" not in MUT:
        p_sync(w, uid, "data")
    return "ok"


def apply_store(w, uid, lg, lgp):
    """The replacement of a keyed file by the store new-<tid>. The file itself says what is happening to it, so a program that
    comes by another name finds out before it reads a page: a mark (before the decision), 'being replaced', the copy, the new head."""
    sec = section(w, lg)
    tid, v = sec.tid, w.cells(uid)
    if v[0] == "S" and v[1] == tid:
        if "act-on-the-cache" not in MUT:
            p_sync(w, uid, "store (as found)")
        return "ok"
    if v[0] == "S" and (v[3] is None or v[3][1] != tid) and "store-not-marked" not in MUT:
        return "left"
    if "store-head-kept" in MUT:
        p_val(w, uid, ("BROKEN",))
    elif v[0] == "S":
        p_val(w, uid, ("R", tid, lgp))
        p_sync(w, uid, "store (being replaced)")
    p_sync(w, uid, "store (pages)")
    p_val(w, uid, ("S", tid, w.cells(w.names[sec.T[2]])[2], None))
    p_sync(w, uid, "store (head)")
    return "ok"


# ----------------------------------------------------------------------------------------------------------------------
# COMMIT and ROLLBACK (design 6)
# ----------------------------------------------------------------------------------------------------------------------
def dpath(path):
    return "D:" + path


def log_path(path, who):
    return f"{dpath(path)}/log-{who}"


def persist_names(w, path, name):
    """A file in the lock directory decides nothing before its name and its directory's name are durable."""
    if "log-name-not-synced" in MUT:
        return
    if not w.durable_name(name):
        p_syncdir(w, dpath(path))
    if not w.durable_name(dpath(path)):
        p_syncdir(w, ".")


def make_in_dir(w, path, name, typ, who):
    """Make a file in the lock directory. Another program's entry step may take the empty directory away in between: once more."""
    while True:
        if dpath(path) not in w.names:
            p_create(w, dpath(path), "D", who)
        try:
            return p_create(w, name, typ, who)
        except Missing:
            pass


def look(w, dec):
    """What the decide file says: 'C' decided, 'U' undecided, None: nobody can tell from here."""
    if dirof(dec) in w.flags or dirof(dec) not in w.names or dec not in w.names:
        return "U" if "missing-means-undecided" in MUT else None
    u = w.ino[w.names[dec]][5]
    if ("C",) in u and "act-on-the-cache" not in MUT:
        p_sync(w, w.names[dec], "decide (as found)")
    return None if not u else "C" if ("C",) in u else "U"


def release(w, who):
    w.locks = {n: h for n, h in w.locks.items() if h != who or not n.startswith(("rec:", "excl:"))}


def commit(w, who, tid, files, stores):
    """files: (path, uid, log) each, stores: (path, uid) each with an in-file transaction. '00'; '30': not committed, rolled
    back; 'owed': committed, not yet in every file; 'unknown': the medium has not said whether it is committed."""
    if any(log_path(path, who) not in w.names or w.names[log_path(path, who)] != lg for path, _, lg in files):
        raise Violation(f"L: the log of the live transaction {tid} was taken away")
    several = len(files) + len(stores) > 1
    dec, holds, marked = None, None, []
    if not files and not several:                                # one keyed file: the store's own COMMIT, as it is today
        path, uid = stores[0]
        w.tx[tid] = "maybe"
        p_val(w, uid, lambda v: ("S", v[1], v[2] + v[3][2], None))
        p_sync(w, uid, "store (commit)")
        w.tx[tid] = "yes"
        release(w, who)
        return "00"
    try:
        if several:
            first = (files or stores)[0][0]
            dec = f"{dpath(first)}/dec-{tid}"
            du = make_in_dir(w, first, dec, "u", who)
            w.locks["log:" + dec] = who
            p_unit(w, du, ("U", tuple([f[0] for f in files] + [s[0] for s in stores])))
            if "decide-not-synced-first" not in MUT:
                p_sync(w, du, "decide U")
                persist_names(w, first, dec)
        for path, uid, lg in files:
            sec = section(w, lg)
            if sec.N is not None and "created-name-not-synced" not in MUT:
                p_syncdir(w, dirof(path))
            persist_names(w, path, log_path(path, who))
            if sec.T is not None and sec.T[2]:
                p_sync(w, w.names[sec.T[2]], "new store")
                if "store-not-marked" not in MUT:
                    p_sync(w, lg, "log (before the mark)")
                    marked.append(uid)
                    p_val(w, uid, lambda v: ("S", v[1], v[2], ("replace", tid, log_path(path, who))))
                    p_sync(w, uid, "store (mark)")
            if not several and w.ino[uid][0] == "d" and sec.T is None and sec.A and RULE == "reserve":
                w.lock(app(uid), who)                            # one file: where the space will be goes with the decision, one sync for both
                holds = uid
            if w.ino[uid][0] == "d" and sec.D is None and "before-not-synced" not in MUT:
                p_sync(w, uid, "data (what stands before)")      # the images before, the replaced content, what precedes the space
            if holds is not None:
                measure(w, uid, lg, sec)
            if not several:
                w.tx[tid] = "maybe"
            p_unit(w, lg, ("P", dec))
            if "P-not-synced" not in MUT:
                p_sync(w, lg, "log P")
        for path, uid in stores:
            p_val(w, uid, lambda v: ("S", v[1], v[2], ("prepared", tid, v[3][2], dec)))
            if "prepare-not-synced" not in MUT:
                p_sync(w, uid, "store (prepare)")
        if several:
            w.tx[tid] = "maybe"
            p_unit(w, du, ("C",))
            if "decision-not-synced" not in MUT:
                p_sync(w, du, "decide C")
        w.tx[tid] = "yes"
    except Refused:
        try:                                                     # take back what was to decide, and have that acknowledged
            if w.tx[tid] == "maybe" and "refused-sync-ignored" not in MUT:
                if several:
                    p_cutlog(w, du, 1)
                    p_sync(w, du, "decide (taken back)")
                elif section(w, files[0][2]).P:
                    p_cutlog(w, files[0][2], section(w, files[0][2]).at_P)
                    p_sync(w, files[0][2], "log (taken back)")
            for uid in marked:
                p_val(w, uid, lambda v: ("S", v[1], v[2], None))
                p_sync(w, uid, "store (mark removed)")
        except Refused:
            if holds is not None:
                w.unlock(app(holds), who)
            return "unknown"
        if holds is not None:
            w.unlock(app(holds), who)
        rollback(w, who, tid, files, stores, dec)
        return "30"
    st = finish(w, who, files, stores, dec, holds)
    if holds is not None:
        w.unlock(app(holds), who)
    return st


def end_section(w, lg, dec):
    """The unit Z: this file needs its log no more. It is durable before anything that relies on it: the decide file's removal,
    and the release of a record that was rewritten (a later change may set it back to its old value, and a log that came back
    without its Z would undo that)."""
    sec = section(w, lg)
    if not sec.Z:
        p_unit(w, lg, ("Z",))
    if (dec and "Z-not-synced" not in MUT) or (sec.W and "rewrite-forgotten-early" not in MUT):
        p_sync(w, lg, "log Z")


def finish(w, who, files, stores, dec, holds=None):
    """After the decision: bring it into every file, then forget it. Later statements try again while it is owed."""
    st = "00"
    for path, uid, lg in files:
        sec = section(w, lg)
        try:
            if sec.Z:
                pass
            elif sec.T is not None and sec.T[2]:
                apply_store(w, uid, lg, log_path(path, who))
                p_remove(w, sec.T[2])
            else:
                apply_plain(w, who, path, uid, lg, fresh=holds == uid, live=True)
            end_section(w, lg, dec)
            if dec and ("s", path) not in w.ino[w.names[dec]][5]:
                p_unit(w, w.names[dec], ("s", path))
        except Refused:
            st = "owed"
    for path, uid in stores:
        v = w.cells(uid)
        try:
            if v[3] is not None:
                p_val(w, uid, lambda v: ("S", v[1], v[2] + v[3][2], None))
            p_sync(w, uid, "store (commit)")
            if ("s", path) not in w.ino[w.names[dec]][5]:
                p_unit(w, w.names[dec], ("s", path))
        except Refused:
            st = "owed"
    if st == "00":
        if dec:
            try:
                p_remove(w, dec)
            except Refused:
                pass
            w.unlock("log:" + dec, who)
        release(w, who)
    return st


def rollback(w, who, tid, files, stores, dec=None):
    w.tx[tid] = "none"

    ended = True

    def attempt(step, *args):
        nonlocal ended
        try:
            step(w, *args)
        except Refused:
            ended = False
    for path, uid, lg in files:
        sec = section(w, lg)
        if sec.H is None or sec.tid != tid:
            continue
        if sec.N is not None:
            attempt(remove_created, who, path, sec)
        if sec.T is not None and sec.T[2]:
            attempt(p_remove, sec.T[2])
        attempt(p_unit, lg, ("Z",))
        if dec and "Z-not-synced" not in MUT:
            attempt(p_sync, lg, "log Z")
    for path, uid in stores:
        attempt(p_val, uid, lambda v: ("S", v[1], v[2], None))
        if dec and "Z-not-synced" not in MUT:
            attempt(p_sync, uid, "store (rolled back)")
    if dec in w.names:
        if ended:
            attempt(p_remove, dec)
        w.unlock("log:" + dec, who)
    release(w, who)


def remove_created(w, who, path, sec):
    """The empty file an undecided transaction created goes, if it is that file, still empty, and nobody else has it open."""
    uid = w.names.get(path)
    if uid is not None:
        if ident(w, uid) != sec.N and "no-identity-check" not in MUT:
            return
        if w.cells(uid) and "remove-nonempty" not in MUT:
            return
        if "remove-while-open" not in MUT:
            if any(u == uid and h != who for h, u in w.hnd) or w.locks.get(f"excl:{uid}", who) != who:
                return
            w.locks[f"excl:{uid}"] = who                         # as a DELETE FILE asks for it: whoever opens now is refused or waits
        p_remove(w, path, sec.tid, only=uid)
        w.unlock(f"excl:{uid}", who)
    p_syncdir(w, dirof(path))


# ----------------------------------------------------------------------------------------------------------------------
# The entry step (design 7)
# ----------------------------------------------------------------------------------------------------------------------
def entry(w, who, path):
    """'00', or '30' when a transaction cannot be finished or undone from here."""
    d = dpath(path)
    if d not in w.names or d in w.flags:
        return "00"
    if "no-settle-lock" not in MUT:
        w.lock("settle:" + path, who)
    st = "00"
    for lgp in w.listdir(d):
        lock = "log:" + lgp
        if "/new-" in lgp or (lock in w.locks and "ignore-live-owner" not in MUT):
            continue                                             # its owner lives (asked for without waiting)
        if lock not in w.locks:
            w.locks[lock] = who
        try:
            st = max(st, settle(w, who, path, lgp) if "/log-" in lgp else sweep(w, who, lgp))
        except Refused:
            st = "30"
        w.unlock(lock, who)
    if st == "00" and d in w.names and not w.listdir(d):
        try:
            p_remove(w, d)
        except Refused:
            pass
    w.unlock("settle:" + path, who)
    return st


def settle(w, who, path, lgp):
    lg = w.names.get(lgp)
    if lg is None:
        return "00"
    sec = section(w, lg)
    if sec.H is None or sec.Z:
        if sec.Z and sec.P and sec.P[1]:
            p_sync(w, lg, "log (as found)")
            settled(w, who, sec.P[1], path)
        p_remove(w, lgp)
        return "00"
    tid, dec = sec.tid, sec.P[1] if sec.P else None
    decided = sec.P is not None
    if dec:
        says = look(w, dec)
        if says is None:
            return "30"
        decided = says == "C"
    if decided and "act-on-the-cache" not in MUT:                # its owner may have died before the sync: what is read here is made durable before it is acted on
        p_sync(w, lg, "log (as found)")
    uid = w.names.get(path)
    new = sec.T[2] if sec.T is not None else None
    if not decided:
        if sec.N is not None:
            remove_created(w, who, path, sec)
        if new and uid is not None and w.ino[uid][0] == "v":
            v = w.cells(uid)
            if v[0] == "S" and v[3] and v[3][:2] == ("replace", tid):
                p_val(w, uid, lambda v: ("S", v[1], v[2], None))
                p_sync(w, uid, "store (mark removed)")
    else:
        want = sec.N if sec.N is not None else sec.H[2]
        if uid is None or (ident(w, uid) != want and "no-identity-check" not in MUT):
            if sec.D is None:
                w.flags |= {"told:" + tid}
            else:
                p_syncdir(w, dirof(path))
        elif (apply_store(w, uid, lg, lgp) if new else apply_plain(w, who, path, uid, lg)) == "left":
            w.flags |= {"told:" + tid}
    if new:
        p_remove(w, new)
    end_section(w, lg, dec)
    if dec:
        settled(w, who, dec, path)
    p_remove(w, lgp)
    return "00"


def sweep(w, who, dec):
    """A decide file whose owner is dead: the entry step of the first participant looks at those that have not told of their end.
    One is at its end when its file is where it was, no log beside it names this decide file, and (keyed) the store has no mark."""
    if dec not in w.names:
        return "00"
    units = w.ino[w.names[dec]][5]
    if not units:
        p_remove(w, dec)                                         # never made whole: no participant names it
        return "00"
    for path in units[0][1]:
        uid, d = w.names.get(path), dpath(path)
        if ("s", path) in units or d in w.flags or (uid is None and d != dirof(dec)):
            continue                                             # told already, or out of reach: its file is not where it was
        if any("/log-" in p and (section(w, w.names[p]).P or ("", ""))[1] == dec for p in w.listdir(d)):
            continue                                             # its own log will tell
        if uid is None or w.ino[uid][0] == "d" or (w.cells(uid)[0] == "S" and not w.cells(uid)[3]):
            if uid is not None and w.ino[uid][0] == "v" and "act-on-the-cache" not in MUT:
                p_sync(w, uid, "store (as found)")
            settled(w, who, dec, path)
    retire(w, who, dec)
    return "00"


def retire(w, who, dec):
    """When every participant has told of its end the decide file goes."""
    u = w.ino[w.names[dec]][5] if dec in w.names else ()
    if u and set(u[0][1]) == {x[1] for x in u if x[0] == "s"}:
        p_remove(w, dec)
        if not w.listdir(dirof(dec)):
            p_remove(w, dirof(dec))


def settled(w, who, dec, path):
    """Participant `path` needs the decision no more."""
    if dec not in w.names:
        return
    if "decide-removed-early" in MUT:
        p_remove(w, dec)
        return
    du = w.names[dec]
    w.lock("decide:" + dec, who)
    if ("s", path) not in w.ino[du][5]:
        p_unit(w, du, ("s", path))
    w.unlock("decide:" + dec, who)
    retire(w, who, dec)


def open_store(w, who, path):
    """A program opens a keyed file by any name: the entry step of the name, then what the file says of itself."""
    st = entry(w, who, path)
    uid = w.names.get(path)
    if st != "00" or uid is None:
        return st
    v = w.cells(uid)
    if v[0] == "BROKEN":
        raise Violation(f"I2: a program works in the store {path}, which is half replaced and does not say so")
    mark = ("replace", v[1], v[2]) if v[0] == "R" else v[3]
    if mark is None or mark[1][0].upper() in {h for n, h in w.locks.items() if n.startswith("log:")}:
        return "00"                                              # nothing open, or its owner lives and its locks govern
    if mark[0] == "replace":
        if mark[2] not in w.names or dirof(mark[2]) in w.flags:
            return "30"
        return entry(w, who, dirof(mark[2])[2:])
    if mark[0] == "open":
        p_val(w, uid, lambda v: ("S", v[1], v[2], None) if v[3] == mark else v)
        return "00"
    says = look(w, mark[3])
    if says is None:
        return "30"
    p_val(w, uid, lambda v: ("S", v[1], v[2] + (mark[2] if says == "C" else ()), None) if v[3] == mark else v)
    p_sync(w, uid, "store (settled)")
    settled(w, who, mark[3], CUR.links.get(path, path))
    return "00"


# ----------------------------------------------------------------------------------------------------------------------
# The statements of a transaction. A's state: (next statement, transaction number, ((path, uid, log), ...), ((path, uid), ...))
# ----------------------------------------------------------------------------------------------------------------------
def begin_on(w, who, tid, path, files, made=None):
    """The log of the file with this transaction's header. The first change of a file made the log, after the entry step its
    OPEN runs; the run unit keeps it for its later transactions."""
    for f in files:
        if f[0] == path:
            return f, files
    lgp, uid = log_path(path, who), made or w.names.get(path)
    if uid is None:
        raise Refused()                                          # the OPEN finds no file
    if lgp not in w.names:
        make_in_dir(w, path, lgp, "u", who)
        w.locks["log:" + lgp] = who
    lg = w.names[lgp]
    p_unit(w, lg, ("H", tid, ident(w, uid)))
    w.ch[tid] = {**w.ch[tid], "home": w.ch[tid]["home"] | {uid}}
    f = (path, uid, lg)
    return f, files + (f,)


class Dict(dict):
    """A dict that sorts and hashes: the oracle's record of one transaction."""
    def __hash__(self):
        return hash(tuple(sorted((k, v if not isinstance(v, frozenset) else tuple(sorted(v))) for k, v in self.items())))

    def __lt__(self, other):
        return str(self) < str(other)


def note(w, tid, what):
    w.ch[tid] = {**w.ch[tid], "do": w.ch[tid]["do"] + (what,)}


def start_tx(w, tid):
    if tid not in w.tx:
        w.tx[tid] = "open"
        w.ch[tid] = {"home": frozenset(), "do": ()}


def exclusive(w, uid, who):
    if any(u == uid and h != who for h, u in w.hnd):
        raise Blocked()
    w.lock(f"excl:{uid}", who, bounded=True)


def statement(w, who="A"):
    i, n, files, stores = w.A
    k, *arg = CUR.program[i]
    tid = f"a{n}"
    start_tx(w, tid)
    try:
        if k not in ("CM", "RB", "END") and not any(f[0] == arg[0] for f in files + stores):
            op = open_store if arg[0] in CUR.stores else entry    # the file's OPEN
            if op(w, who, arg[0]) != "00":
                raise Refused()
        if k in ("W", "RW", "OO", "KOO", "DF"):
            f, files = begin_on(w, who, tid, arg[0], files)
            uid, lg = f[1], f[2]
        if k == "W":
            note(w, tid, ("A", *arg))
            p_unit(w, lg, ("A", rec(arg[1])))
        elif k == "RW":
            slot, token = arg[1:]
            w.lock(f"rec:{uid}:{slot}", who, bounded=True)
            note(w, tid, ("W", *arg))
            w.rew += ((uid, slot, tid, token),)
            p_unit(w, lg, ("W", slot, w.cells(uid)[slot_off(slot):slot_off(slot) + 2], rec(token)))
        elif k in ("OO", "DF"):                                  # OPEN OUTPUT of a file that exists, DELETE FILE: exclusive until the COMMIT
            exclusive(w, uid, who)
            note(w, tid, ("T", *arg, tuple([o[2] for o in w.out.get(uid, ())])) if k == "OO" else ("D", *arg))
            p_unit(w, lg, ("T", w.cells(uid), None) if k == "OO" else ("D",))
        elif k == "KOO":
            exclusive(w, uid, who)
            new = f"{dpath(arg[0])}/new-{tid}"
            note(w, tid, ("T", arg[0], tuple([o[2] for o in w.out.get(uid, ())])))
            for t in arg[1]:
                note(w, tid, ("A", arg[0], t))
            p_unit(w, lg, ("T", (), new))                        # named before it is made, so that it is found
            p_val(w, make_in_dir(w, arg[0], new, "v", who), ("S", tid, arg[1], None))
        elif k == "NEW":                                         # an OPEN that creates the file, empty, at once
            note(w, tid, ("N", *arg))
            uid = p_create(w, arg[0], "d", who)
            f, files = begin_on(w, who, tid, arg[0], files, made=uid)
            p_unit(w, f[2], ("N", ident(w, uid)))
            w.flags |= {"N-logged"}
        elif k == "KW":
            uid = w.names[arg[0]]
            v = w.cells(uid)
            note(w, tid, ("A", *arg))
            if v[3] is None:
                stores += ((arg[0], uid),)
                w.locks[f"log:{arg[0]}-{who}"] = who
            p_val(w, uid, lambda v: ("S", v[1], v[2], ("open", tid, (v[3][2] if v[3] else ()) + (arg[1],))))
        elif k == "RB":
            rollback(w, who, tid, files, stores)
            files, stores, n = (), (), n + 1
        else:                                                    # CM; END: the end of the run unit, a COMMIT
            st = commit(w, who, tid, files, stores) if files or stores else "00"
            if st == "owed":                                     # each later statement tries again; here once, then the run unit ends
                dec = next((p for p in w.names if p.endswith("/dec-" + tid)), None)
                st = finish(w, who, files, stores, dec)
            if st in ("owed", "unknown"):
                w.kill(who)
                return
            files, stores, n = (), (), n + 1
            if k == "END":
                for lgp in [p for p in list(w.names) if p.endswith("/log-" + who)]:
                    p_remove(w, lgp)
                    if not w.listdir(dirof(lgp)):
                        p_remove(w, dirof(lgp))
    except Refused:                                              # refused in the middle: item 8's ROLLBACK, and the run unit's end
        if w.tx.get(tid) == "open":
            rollback(w, who, tid, files, stores)
        w.kill(who)
        return
    w.A = (i + 1, n, files, stores)
    if i + 1 == len(CUR.program):
        w.kill(who)


# ----------------------------------------------------------------------------------------------------------------------
# The other actors' events. Each is one step for the others: it runs whole, or not (Blocked) while a lock keeps it out
# ----------------------------------------------------------------------------------------------------------------------
def reach(w, where):
    """The file an outside program works on: by the handle it has open, or by a name."""
    uid = next((u for h, u in w.hnd if h == "O"), None) if where == "handle" else w.names.get(where)
    if uid is None or f"excl:{uid}" in w.locks:
        raise Blocked()
    return uid


def ev_append(where, token):
    def run(w):
        uid = reach(w, where)
        w.lock(app(uid), "O")
        c, r = w.cells(uid), rec(token)
        lead = lead_for(c)
        w.op(uid, ("w", len(c), lead + r, "O"))
        w.nuid += 1
        w.out[uid] = w.out.get(uid, ()) + ((token, len(c) + len(lead), w.nuid),)
        if lead and c[-1] == ZERO:                               # it ended a line of cells the power failure lost: no record of its own
            w.exc[uid] = w.exc.get(uid, ()) + (len(c),)
        w.unlock(app(uid), "O")
    return run


def ev_open(path):
    """A program outside the transaction opens the file by its name (its entry step first) and keeps it open."""
    def run(w):
        if w.hnd or entry(w, "O", path) != "00":
            raise Blocked()
        w.hnd += (("O", reach(w, path)),)
        w.flags |= {"handle"}
    return run


def ev_visit(path, token):
    """A program opens the file by its name, writes a record, and closes it."""
    def run(w):
        if w.hnd or entry(w, "O", path) != "00":
            raise Blocked()
        ev_append(path, token)(w)
    return run


def ev_new_content(path, tokens):
    """A program outside a transaction opens the file by its name for OUTPUT and writes it anew."""
    def run(w):
        uid = w.names.get(path)
        if uid is None or w.hnd or w.A is not None or entry(w, "O", path) != "00":
            raise Blocked()
        w.lock(app(uid), "O")
        w.op(uid, ("l", 0))
        w.op(uid, ("w", 0, tuple([c for t in tokens for c in rec(t)]), "N"))
        w.flush(uid)
        w.kill("O")
        w.out[uid], w.flags = (), w.flags | {"anew"}
    return run


def ev_rewrite(where, slot, token):
    """A REWRITE by a program outside the transaction: it meets the record lock while the owner lives."""
    def run(w):
        uid = reach(w, where)
        c, off = w.cells(uid), slot_off(slot)
        have = c[off:off + 2]
        if f"rec:{uid}:{slot}" in w.locks or len(have) < 2 or have == rec(token) or any(b == ZERO or b[0] == "#" for b in have):
            raise Blocked()
        w.rew += ((uid, slot, have, token),)
        w.op(uid, ("w", off, rec(token), "RW"))
    return run


def ev_tool(kind, path, arg=None):
    """Another tool. What it does is durable at once."""
    def run(w):
        uid = w.names.get(path)
        content = tuple([x for t in CUR.tool_tokens for x in rec(t)])
        if kind == "replace" and uid is not None:
            w.link(path, w.new("d", "tool", content=content), durable=True)
        elif kind == "put":                                      # a new file at a path that has none, with the number of one that is gone
            gone = [v[1] for u, v in w.ino.items() if v[0] == "d" and u not in w.names.values() and not any(h[1] == u for h in w.hnd)]
            if uid is not None or not gone:
                raise Blocked()
            w.link(path, w.new("d", "tool", number=gone[-1], content=arg if arg is not None else content), durable=True)
        elif kind == "remove" and uid is not None:
            w.link(path, None, durable=True)
        elif kind == "rename" and uid is not None:
            w.link(arg, uid, durable=True)
            w.link(path, None, durable=True)
        elif kind == "cut" and uid is not None and len(w.cells(uid)) > arg and app(uid) not in w.locks:
            w.op(uid, ("l", arg))
            w.flush(uid)
            w.out[uid] = tuple(x for x in w.out.get(uid, ()) if x[1] < arg)
        elif kind == "unmount" and dpath(path) in w.names and dpath(path) not in w.flags and w.A is None:
            w.flags |= {dpath(path)}
        elif kind == "mount" and dpath(path) in w.flags:
            w.flags -= {dpath(path)}
        else:
            raise Blocked()
        w.flags |= {f"tool:{kind}"}
    return run


def ev_store_write(path, token):
    def run(w):
        uid = reach(w, path)
        if open_store(w, "O", path) != "00":
            raise Blocked()
        v = w.cells(uid)
        w.op(uid, ("s", ("S", v[1], v[2] + (token,), v[3])))
        w.flush(uid)
        w.nuid += 1
        w.out[uid] = w.out.get(uid, ()) + ((token, 0, w.nuid),)
    return run


def ev_entry(path):
    """A second program's OPEN of the same name: its entry step, whole."""
    def run(w):
        if dpath(path) not in w.names:
            raise Blocked()
        (open_store if path in CUR.stores else entry)(w, "F", path)
        w.kill("F")
    return run


def ev_b_begin(path, token):
    """A second run unit's transaction on the file, open from here on."""
    def run(w):
        if "b1" in w.tx or path not in w.names or entry(w, "B", path) != "00":
            raise Blocked()
        reach(w, path)
        start_tx(w, "b1")
        f, _ = begin_on(w, "B", "b1", path, ())
        note(w, "b1", ("A", path, token))
        p_unit(w, f[2], ("A", rec(token)))
    return run


def ev_b_commit(path):
    def run(w):
        if w.tx.get("b1") != "open":
            raise Blocked()
        commit(w, "B", "b1", ((path, next(iter(w.ch["b1"]["home"])), w.names.get(log_path(path, "B"))),), ())
        w.kill("B")
    return run


def ev_kill(who):
    def run(w):
        if who not in w.locks.values():
            raise Blocked()
        w.kill(who)
    return run


# ----------------------------------------------------------------------------------------------------------------------
# The oracle
# ----------------------------------------------------------------------------------------------------------------------
def in_order(tokens, wanted):
    it = iter(tokens)
    return all(any(t == x for t in it) for x in wanted)


def contents(w):
    return {u: v[5] for u, v in w.ino.items() if v[0] in "dv"}


def check(w0):
    """Run a fault-free entry step on every name, and ask the invariants of what it leaves."""
    global CTL
    saved, CTL = CTL, Ctl(off=True)
    w = w0.clone()
    try:
        sts = {}

        def all_names():
            for path in CUR.paths:
                try:
                    sts[path] = (open_store if path in CUR.stores else entry)(w, "E", path)
                except Blocked:
                    raise Violation(f"L: the entry step on {path} waits for a lock nobody gives back")
                w.kill("E")
        all_names()
        all_names()
        before = contents(w)
        all_names()
        if before != contents(w):
            raise Violation("I5: the entry step run again changes a file")
        alive = {h for n, h in w.locks.items() if n.startswith("log:")}
        if not alive and "00" == max(sts.values()) and not w.flags & {"power", "refused"} and not any(f.startswith("tool:") for f in w.flags):
            left = [p for p in w.names if p.startswith("D:")]
            if left:
                raise Violation(f"I3: left behind in the lock directories: {left}")
        judge(w, sts)
    finally:
        CTL = saved


def judge(w, sts):
    maybe = [t for t, s in w.tx.items() if s == "maybe"]
    first = None
    for yes in itertools.product((True, False), repeat=len(maybe)):
        done = {t for t, s in w.tx.items() if s == "yes"} | {t for t, y in zip(maybe, yes) if y}
        try:
            for path in CUR.paths:
                judge_file(w, path, done, sts)
            return
        except Violation as v:
            first = first or v
    raise first


def judge_file(w, path, done, sts):
    tools = {f for f in w.flags if f.startswith("tool:")}
    told = {f[5:] for f in w.flags if f.startswith("told:")}
    if told and not tools and not CUR.may_tell:
        raise Violation(f"I3: the decided transaction {sorted(told)} is given up with no tool about")
    if any(f.startswith("D:") for f in w.flags):                 # a participant's directory is out of reach: whoever needs it is refused
        if dpath(path) in w.flags or sts.get(path) == "30":
            return
    elif sts.get(path) == "30":
        raise Violation(f"I3: the entry step on {path} answers 30 with every file in reach")
    acts = {}
    for t in sorted(w.ch):
        mine = [x for x in w.ch[t]["do"] if x[1] == path]
        if mine:
            acts[t] = mine
    uid, home = w.names.get(path), CUR.home.get(path)
    init = CUR.init
    if home is None:                                             # the transaction makes this file
        t = next(iter(acts), None)
        if t is None or (uid is not None and w.ino[uid][6] == "tool"):
            return judge_tool(w, uid) if uid is not None else None
        home = next((u for u, v in w.ino.items() if v[0] == "d" and v[6] == "A"), None)
        gone = any(x[0] == "D" for x in acts[t])
        if t in done and not gone:
            if uid is None and not tools:
                raise Violation(f"I3: the file {path} that the decided {t} created is gone")
        elif uid is not None and not w.cells(uid) and w.tx[t] != "open" and "N-logged" in w.flags and not w.flags & {"power", "handle", "refused"}:
            raise Violation(f"I3: the file {path} that the undecided {t} created is still there")
        if uid is None:
            if w.out.get(home) and not tools and "power" not in w.flags:
                raise Violation(f"I2: the records {w.out[home]} went with the file {path}")
            return
        init = ()
    if w.ino[home][0] == "v":
        return judge_store(w, path, home, done, acts)
    if uid is not None and uid != home and w.ino[uid][6] == "tool":
        judge_tool(w, uid)
    replaced_out = {n for t in acts if t in done and t not in told for x in acts[t] if x[0] == "T" and len(x) > 2 for n in x[2]}
    others = [t for t, _, n in w.out.get(home, ()) if n not in replaced_out]
    last = [[x[0] for x in acts[t] if x[0] in "DTN"][-1:] for t in acts if t in done]
    if ["D"] in last and home == CUR.home.get(path):
        if uid == home:
            raise Violation(f"I3: {path} is still there after the COMMIT that removed it")
        if home in w.names.values() and not in_order(tokens_of(w.cells(home), w.exc.get(home, ())), others):
            raise Violation("I2: a record written by another name is gone")
        return
    if uid is None and not tools:
        raise Violation(f"I3: {path} is gone and no decided transaction removed it")
    cells = w.cells(home)
    if "anew" in w.flags:
        if tokens_of(cells) != list(CUR.tool_tokens) + others:
            raise Violation(f"I2: a file that was written anew after the transaction holds {tokens_of(cells)}")
        return
    if uid != home and any(t in done for t in acts):             # moved away: no entry step reaches it. Only what others wrote is asked
        have = Counter(cells)
        have.subtract(Counter([c for t in others for c in rec(t)]))
        if min(have.values(), default=0) < 0:
            raise Violation(f"I2: a record of another program is gone from the file that was moved: {show(cells)}")
        return
    toks = tokens_of(cells, w.exc.get(home, ()))
    if told and CUR.may_tell and any(x[0] == "T" for t in acts if t in told for x in acts[t]):
        if not in_order(toks, others):
            raise Violation(f"I2: a record of another program is gone: {toks}, they wrote {others}")
        return                                                   # given up, and told: the file stays as the others left it
    slots, lists = list(init), {}
    replaced = False
    for t in acts:
        if t in done and t not in told:
            lists[t] = []
            for x in acts[t]:
                if x[0] == "T":
                    replaced, lists[t] = True, []
                elif x[0] == "A":
                    lists[t].append(x[2])
    if "tool:cut" in w.flags:
        return judge_cut(toks, others, lists)
    later = []
    for u, slot, old, new in w.rew:
        if u != home:
            continue
        if not isinstance(old, str):                             # another program's REWRITE stands until a later transaction's
            if slot < len(slots):
                slots[slot] = new
            else:
                later.append((old, new))
        elif old in done and old not in told:
            slots[slot] = [x[3] for x in acts[old] if x[0] == "W" and x[2] == slot][-1]
    if replaced:
        slots = []
        later = []
    want = Counter(slots) + Counter(others)
    for m in lists.values():
        want += Counter(m)
    for old, new in later:
        o = next((t for t in want if rec(t) == old), None)
        if o is not None:
            want[o] -= 1
            want[new] += 1
            for m in lists.values():
                if o in m:
                    m[m.index(o)] = new
                    break
    have, want = Counter(toks), +want
    if "power" in w.flags and any(x[0] == "T" for t in acts for x in acts[t]) and not want - have and all("lost:" + t in w.flags for t in have - want):
        have = want                                              # a record the power took from the file, and the log had kept
    if have != want:
        kind = "I2" if any(have[t] < n for t, n in Counter(others).items()) or toks[:len(slots)] != slots else "I3"
        if kind == "I3" and have[ZERO] == 0 and any(want[t] > have[t] and t in others for t in want):
            kind = "I2/I3"
        raise Violation(f"{kind}: {path} holds {toks}, expected {sorted(want.elements())} (others wrote {others}, decided {sorted(done)})")
    if toks[:len(slots)] != slots:
        raise Violation(f"I2: the records that were there changed: {toks}, expected first {slots}")
    for t, m in lists.items():
        if not in_order(toks[len(slots):], m):
            raise Violation(f"I6: the records of {t} are not in its order: {toks}")


def judge_tool(w, uid):
    have = tokens_of(w.cells(uid))
    if any(uid in c["home"] for c in w.ch.values()):
        return                                                   # the transaction began on it
    if have != list(CUR.tool_tokens) + [t for t, *_ in w.out.get(uid, ())] and w.ino[uid][3] != ():
        raise Violation(f"I4: the file another tool put there was changed: {have}")


def judge_cut(toks, others, lists):
    """Somebody cut the file: what was behind the cut is gone by his will. Nothing is there twice and what came after is there."""
    have = Counter(toks)
    want = Counter(others)
    for m in lists.values():
        want += Counter(m)
    for t in others:
        if not have[t]:
            raise Violation(f"I2: a record written after the cut is gone: {toks}")
    for t in want:
        if have[t] > want[t]:
            raise Violation(f"I3: a record is there twice after a cut: {toks}")


def judge_store(w, path, uid, done, acts):
    v = w.cells(uid)
    if v[0] != "S":
        raise Violation(f"I3: the store {path} is left half replaced: {v}")
    if v[3] is not None and v[3][1][0].upper() not in w.locks.values():
        raise Violation(f"I3: a dead transaction is left in the store {path}: {v}")
    want = Counter(CUR.kinit)
    replaced_out = {n for t in acts if t in done for x in acts[t] if x[0] == "T" for n in x[2]}
    for t in acts:
        if t in done:
            if any(x[0] == "T" for x in acts[t]):
                want = Counter()
            want += Counter(x[2] for x in acts[t] if x[0] == "A")
    others = [t for t, _, n in w.out.get(uid, ()) if n not in replaced_out]
    want += Counter(others)
    if Counter(v[2]) != want:
        kind = "I2" if any(t not in v[2] for t in others) else "I3"
        raise Violation(f"{kind}: the store {path} holds {sorted(v[2])}, expected {sorted(want.elements())}")


# ----------------------------------------------------------------------------------------------------------------------
# The power failure
# ----------------------------------------------------------------------------------------------------------------------
def subsets(n):
    if n <= 6:
        return itertools.product((1, 0), repeat=n)
    out = {(1,) * n, (0,) * n}
    for i in range(n):
        out |= {(1,) * i + (0,) * (n - i), (1,) * i + (0,) + (1,) * (n - i - 1), (0,) * i + (1,) + (0,) * (n - i - 1)}
    return sorted(out)


def file_after_power(typ, dur, pend):
    """Every content the medium may show of one file: (content, spans another program lost, slots whose REWRITE is lost)."""
    if typ == "v":
        return [(v, (), ()) for v in {dur} | {op[1] for op in pend}]
    res = set()
    spaces = [i for i, op in enumerate(pend) if op[-1] == "R"]
    for keep in subsets(len(pend)):
        for bare in (False, True) if any(keep[i] for i in spaces) else (False,):
            c, lost, rews, uncut = dur, [], [], False
            for k, op in zip(keep, pend):
                if typ == "u":
                    c = overlay_units(c, op) if k else c
                elif op[0] == "l" and not k:
                    uncut = True
                elif k and uncut and op[-1] == "O":
                    c = overlay(c, op)
                    lost.append((op[1], len(op[2])))             # it lies over content whose cut was lost, and may go with it
                elif k and bare and op[-1] == "R" and op[1] + len(op[2]) > len(c):
                    c = overlay(c, ("l", op[1] + len(op[2])))    # the length was saved and the bytes were not
                elif k:
                    c = overlay(c, op)
                elif op[-1] == "O":
                    lost.append((op[1], len(op[2])))
                elif op[-1] == "RW":
                    rews.append((op[1] // 2, op[2]))
            if typ == "u" and HOLE in c:
                c = c[:c.index(HOLE)]                            # a unit that is lost ends the log
            res.add((c, tuple(lost), tuple(rews)))
    return list(res)


def after_power(w):
    """Every world the power failure may leave."""
    per = [(uid, file_after_power(v[0], v[3], v[4])) for uid, v in sorted(w.ino.items()) if v[4]]
    hist = {}
    for path, uid in w.np:
        hist.setdefault(path, [w.dnames.get(path)]).append(uid)
    names = [(p, list(dict.fromkeys(h))) for p, h in sorted(hist.items())]
    base = w.clone()
    for who in "ABEFO":
        base.kill(who)
    base.np, base.flags, base.names = (), base.flags | {"power"}, dict(w.dnames)
    choices = [c for _, c in per] + [c for _, c in names]
    size = 1
    for c in choices:
        size *= len(c)
    out = {}
    for combo in itertools.product(*choices) if size <= 4096 else pairs(choices):
        x = base.clone()
        for (uid, _), (c, lost, rews) in zip(per, combo):
            t, n, b, _, _, _, m = x.ino[uid]
            x.ino[uid] = (t, n, b, c, (), c, m)
            if lost:
                gone = {o + i for o, k in lost for i in range(k)}
                x.flags |= {"lost:" + o[0] for o in x.out.get(uid, ()) if o[1] in gone}
                x.out[uid] = tuple(o for o in x.out.get(uid, ()) if o[1] not in gone)
                x.exc[uid] = tuple(sorted(set(x.exc.get(uid, ())) | {g for g in gone if g < len(c) and c[g] == ZERO}))
            for slot, cells in rews:
                x.rew = tuple(r for r in x.rew if not (r[0] == uid and r[1] == slot and not isinstance(r[2], str) and rec(r[3]) == cells))
        for (p, _), u in zip(names, combo[len(per):]):
            if u is None:
                x.names.pop(p, None)
            else:
                x.names[p] = u
        for p in [p for p in x.names if dirof(p) != "." and dirof(p) not in x.names]:
            del x.names[p]
        x.dnames = dict(x.names)
        out[key_of(x)] = x
    return list(out.values())


def pairs(choices):
    seen = set()
    for base in (0, -1):
        b = [c[base] for c in choices]
        for i, j in itertools.combinations(range(len(choices)), 2):
            for u in choices[i]:
                for v in choices[j]:
                    t = list(b)
                    t[i], t[j] = u, v
                    if tuple(t) not in seen:
                        seen.add(tuple(t))
                        yield tuple(t)


# ----------------------------------------------------------------------------------------------------------------------
# The search
# ----------------------------------------------------------------------------------------------------------------------
def key_of(w):
    """A world's key. The oracle's records hold no order of their own, so equal worlds have equal keys."""
    parts = []
    for f in FIELDS:
        v = getattr(w, f)
        if f == "ch":
            parts.append(tuple([(t, c["home"], c["do"]) for t, c in sorted(v.items())]))
        elif isinstance(v, dict):
            parts.append(tuple(sorted(v.items())))
        else:
            parts.append(v)
    return tuple(parts)


class Scenario:
    def __init__(self, name, program, events=None, kind="fixed", init=("c1", "c2"), kinit=("k1",), files=("F",), stores=(), absent=(),
                 links=None, handle=False, open_line=False, tool_tokens=("z1", "z2"), budget=(2, 1, 2), deep=(3, 2, 3), may_tell=False,
                 dir_there=False, faults=("die", "refuse", "power")):
        self.name, self.program, self.events, self.kind, self.init, self.kinit = name, program, events or {}, kind, init, kinit
        self.files, self.stores, self.absent, self.links, self.handle = files, stores, absent, links or {}, handle
        self.open_line, self.tool_tokens, self.budget, self.deep, self.may_tell = open_line, tool_tokens, budget, deep, may_tell
        self.faults, self.dir_there = faults, dir_there
        self.paths = tuple(files) + tuple(stores) + tuple(absent)
        self.home = {}

    def start(self, budget):
        w = World()
        for path in self.files + self.stores:
            if path in self.files:
                c = tuple([x for t in self.init for x in rec(t)])
                uid = w.new("d", "user", content=c[:-1] if self.open_line else c)
            else:
                uid = w.new("v", "user", content=("S", "0", self.kinit, None))
            w.link(path, uid, durable=True)
            self.home[path] = uid
        for g, f in self.links.items():
            w.link(g, w.names[f], durable=True)
        if self.handle:
            w.hnd, w.flags = (("O", self.home[self.files[0]]),), frozenset({"handle"})
        if self.dir_there:                                       # another run unit has its log there, on this file's former self
            w.link(dpath(self.paths[0]), w.new("D", "X"), durable=True)
            w.link(log_path(self.paths[0], "X"), w.new("u", "X"), durable=True)
            w.locks["log:" + log_path(self.paths[0], "X")] = "X"
        w.A, w.bud = (0, 1, (), ()), budget
        return w


def trail(path, last=""):
    out = [last]
    while path is not None:
        out.append(path[0])
        path = path[1]
    return " > ".join(x for x in reversed(out) if x)


def explore(sc, budget=None):
    """Search every state of the scenario; (states, runs, the first violation with its path, or None)."""
    global CUR, KIND, CTL
    CUR, KIND = sc, sc.kind
    w = sc.start(budget or sc.budget)
    seen, stack, runs = {key_of(w)}, [(w, None)], 0
    while stack:
        w, path = stack.pop()
        faults, evs, ents = w.bud
        try:
            check(w)
        except Violation as v:
            return len(seen), runs, f"{v}  [{trail(path)}]"
        acts = []
        if w.A is not None:
            acts.append(("A:" + " ".join(map(str, sc.program[w.A[0]])), statement, w.bud, "A"))
            if faults:
                acts.append(("A dies", ev_kill("A") if "A" in w.locks.values() else lambda x: x.kill("A"), (faults - 1, evs, ents), None))
        if faults and "power" in sc.faults:
            acts.append(("power", None, (faults - 1, evs, ents), None))
        if w.A is None and ents:
            for p in sc.paths:
                if dpath(p) in w.names or p in sc.stores:
                    acts.append((f"entry {p}", lambda x, p=p: (open_store if p in sc.stores else entry)(x, "E", p), (faults, evs, ents - 1), "E"))
        if evs:
            acts += [(name, ev, (faults, evs - 1, ents), None) for name, ev in sc.events.items()]
        for name, act, bud, who in acts:
            plans = [(0, None, None)]
            for at, kind, ev in plans:                           # the first run counts the operations and adds the others
                x = w.clone()
                x.bud = bud if not at else (bud[0], bud[1] - 1, bud[2]) if ev else (bud[0] - 1, bud[1], bud[2])
                CTL = Ctl(at, kind, sc.events[ev] if ev else None, off=who is None)
                results = [x]
                if kind == "refuse":
                    x.flags |= {"refused"}
                try:
                    if act is None:
                        raise Power()
                    act(x)
                    if who == "E":
                        x.kill("E")
                except Died:
                    x.kill(who)
                except Power:
                    results = after_power(x)
                except Blocked:
                    results = []
                except Refused:
                    x.kill(who)
                except Violation as v:
                    return len(seen), runs, f"{v}  [{trail(path, name + (f' ({ev or kind} at {at})' if at else ''))}]"
                runs += 1
                if not at and who is not None:
                    if bud[0]:
                        plans += [(j, k, None) for j in range(1, CTL.n + 1) for k in sc.faults]
                    if bud[1]:
                        plans += [(j, None, e) for j in range(1, CTL.n + 1) for e in sc.events]
                for r in results:
                    k = key_of(r)
                    if k not in seen:
                        seen.add(k)
                        stack.append((r, (name + (f" ({ev or kind} at {at})" if at else ""), path)))
    return len(seen), runs, None


# ----------------------------------------------------------------------------------------------------------------------
# The scenarios
# ----------------------------------------------------------------------------------------------------------------------
W1, W2, END = ("W", "F", "a1"), ("W", "F", "a2"), ("END",)
H, G = "handle", "G"
LINK = {"G": "F"}

SCENARIOS = [
    # the appended records beside programs that take no entry step
    Scenario("append, a program that had the file open", [W1, W2, END],
             {"O writes o1": ev_append(H, "o1"), "O writes a1": ev_append(H, "a1"), "O writes a2": ev_append(H, "a2")}, handle=True),
    Scenario("append, a program by another name", [W1, W2, END], {"G writes o1": ev_append(G, "o1"), "G writes a1": ev_append(G, "a1")}, links=LINK),
    Scenario("append one record, two of others", [W1, END], {"G writes a1": ev_append(G, "a1"), "G writes o1": ev_append(G, "o1")}, links=LINK, budget=(2, 2, 2)),
    Scenario("append equal records", [W1, W1, END], {"O writes a1": ev_append(H, "a1")}, handle=True, budget=(2, 2, 2)),
    Scenario("append, line sequential", [W1, W2, END], {"G writes o1": ev_append(G, "o1"), "G writes a1": ev_append(G, "a1"),
             "G writes an empty line": ev_append(G, "")}, links=LINK, kind="line"),
    Scenario("append, the file ends in an open line", [W1, W2, END], {"G writes o1": ev_append(G, "o1"), "G writes a1": ev_append(G, "a1")},
             links=LINK, kind="line", open_line=True),
    Scenario("append to an empty file", [W1, W2, END], {"G writes o1": ev_append(G, "o1"), "G writes a1": ev_append(G, "a1")}, links=LINK, init=()),
    Scenario("append, then the record is rewritten", [W1, W2, END], {"O rewrites 2": ev_rewrite(H, 2, "q1"), "O rewrites 3": ev_rewrite(H, 3, "q1")}, handle=True),
    Scenario("two transactions in one log", [W1, ("CM",), W2, END], {"O writes a1": ev_append(H, "a1")}, handle=True),
    Scenario("append, the file is cut", [W1, W2, END], {"cut to 2 records": ev_tool("cut", "F", 4), "cut to 1": ev_tool("cut", "F", 2), "cut to 3": ev_tool("cut", "F", 6),
             "O writes o1": ev_append(H, "o1")}, handle=True),
    # REWRITE and ROLLBACK
    Scenario("rewrite and append", [("RW", "F", 0, "b1"), W1, END], {"O rewrites 0": ev_rewrite(H, 0, "q1"), "O writes o1": ev_append(H, "o1")}, handle=True),
    Scenario("rewrite twice, two records", [("RW", "F", 0, "b1"), ("RW", "F", 0, "b2"), ("RW", "F", 1, "b3"), END], {"O rewrites 1": ev_rewrite(H, 1, "q1")}, handle=True),
    Scenario("ROLLBACK, then more", [W1, ("RW", "F", 0, "b1"), ("RB",), W2, END], {"O writes o1": ev_append(H, "o1")}, handle=True),
    # OPEN OUTPUT, creation, DELETE FILE
    Scenario("OPEN OUTPUT of a file that exists", [("OO", "F"), W1, END], {"G writes o1": ev_append(G, "o1"), "G writes a1": ev_append(G, "a1")}, links=LINK, budget=(2, 1, 2)),
    Scenario("OPEN OUTPUT, no record", [("OO", "F"), END], {"G writes o1": ev_append(G, "o1")}, links=LINK, budget=(2, 2, 2), may_tell=True),
    Scenario("append, then OPEN OUTPUT", [W1, ("RW", "F", 0, "b1"), ("OO", "F"), W2, END], {"entry F": ev_entry("F")}, budget=(2, 1, 1)),
    Scenario("DELETE FILE", [("DF", "F"), END], {"G writes o1": ev_append(G, "o1")}, links=LINK, budget=(2, 2, 2)),
    Scenario("DELETE FILE, a new file with the number", [("DF", "F"), END], {"a file is put there": ev_tool("put", "F")}, budget=(2, 1, 2)),
    Scenario("DELETE FILE, then OPEN OUTPUT", [("DF", "F"), ("OO", "F"), W1, END], budget=(2, 0, 2)),
    Scenario("creation", [("NEW", "F"), W1, END], {"O opens F": ev_open("F"), "O writes o1": ev_append(H, "o1"), "O visits F": ev_visit("F", "o1")}, files=(), absent=("F",), budget=(2, 2, 2)),
    Scenario("creation beside another's lock directory", [("NEW", "F"), W1, END], {}, files=(), absent=("F",), budget=(2, 0, 2), dir_there=True),
    Scenario("creation, no record", [("NEW", "F"), END], {"entry F": ev_entry("F")}, files=(), absent=("F",)),
    Scenario("creation, ROLLBACK", [("NEW", "F"), W1, ("RB",), END], {"O opens F": ev_open("F"), "O writes o1": ev_append(H, "o1")}, files=(), absent=("F",), budget=(1, 2, 2)),
    Scenario("creation, then a tool", [("NEW", "F"), W1, END], {"replaced": ev_tool("replace", "F"), "removed": ev_tool("remove", "F"), "put": ev_tool("put", "F"),
             "an empty one is put": ev_tool("put", "F", ())}, files=(), absent=("F",), budget=(1, 2, 2)),
    # another tool
    Scenario("append, then a tool", [W1, ("RW", "F", 0, "b1"), END], {"replaced": ev_tool("replace", "F"), "removed": ev_tool("remove", "F"), "put": ev_tool("put", "F"),
             "renamed": ev_tool("rename", "F", "H")}, budget=(1, 2, 2)),
    Scenario("OPEN OUTPUT, then a tool", [("OO", "F"), W1, END], {"replaced": ev_tool("replace", "F"), "renamed": ev_tool("rename", "F", "H")}, budget=(1, 2, 2)),
    # two transactions, two entry steps, a live owner
    Scenario("a second transaction on the file", [W1, END], {"B begins": ev_b_begin("F", "b9"), "B commits": ev_b_commit("F"), "B dies": ev_kill("B")}, budget=(1, 3, 2), deep=(2, 3, 2)),
    Scenario("two entry steps at once", [W1, ("RW", "F", 0, "b1"), END], {"entry F": ev_entry("F"), "O writes o1": ev_append(G, "o1"),
             "F is written anew": ev_new_content("F", ("c1", "z2"))}, links=LINK, budget=(2, 1, 2), tool_tokens=("c1", "z2")),
    Scenario("creation, two entry steps", [("NEW", "F"), W1, END], {"entry F": ev_entry("F")}, files=(), absent=("F",), budget=(2, 1, 2)),
    # one COMMIT over several files
    Scenario("two plain files", [W1, ("W", "F2", "a2"), END], {"O writes a1": ev_append(H, "a1"), "entry F2": ev_entry("F2")}, files=("F", "F2"), handle=True, init=("c1",), budget=(2, 1, 2)),
    Scenario("a plain and a keyed file", [W1, ("KW", "K", "a2"), END], {"K written": ev_store_write("K", "o1"), "entry F": ev_entry("F")}, stores=("K",), init=("c1",), budget=(2, 1, 2)),
    Scenario("two keyed files", [("KW", "K", "a1"), ("KW", "K2", "a2"), END], {"KG written": ev_store_write("KG", "o1")}, files=(), stores=("K", "K2"), links={"KG": "K"}, budget=(2, 1, 2)),
    Scenario("one keyed file", [("KW", "K", "a1"), END], {"K written": ev_store_write("K", "o1")}, files=(), stores=("K",), faults=("die", "power")),
    Scenario("a created and a removed file", [("NEW", "F"), ("DF", "F2"), END], {"entry F": ev_entry("F")}, files=("F2",), absent=("F",), init=("c1",), budget=(2, 1, 2)),
    Scenario("two files, the first out of reach", [W1, ("KW", "K", "a2"), END], {"unmounted": ev_tool("unmount", "F"), "mounted": ev_tool("mount", "F")}, stores=("K",), init=("c1",), budget=(1, 2, 3)),
    Scenario("two transactions over two files", [W1, ("W", "F2", "a2"), ("CM",), ("W", "F2", "a3"), ("RW", "F", 0, "b1"), END], {}, files=("F", "F2"), init=("c1",), budget=(1, 0, 2), deep=(2, 0, 2)),
    # a keyed file replaced
    Scenario("OPEN OUTPUT of a keyed file", [("KOO", "K", ("a1",)), END], {"KG written": ev_store_write("KG", "o1")}, files=(), stores=("K",), links={"KG": "K"}, budget=(2, 1, 2)),
    Scenario("a keyed file replaced beside a plain one", [("KOO", "K", ("a1",)), W1, END], {"KG written": ev_store_write("KG", "o1")}, stores=("K",), links={"KG": "K"}, init=("c1",), budget=(1, 1, 2), deep=(2, 1, 2)),
]
BY_NAME = {s.name: s for s in SCENARIOS}
APP_H, APP_G, APP_1, APP_L = (SCENARIOS[i].name for i in (0, 1, 2, 4))

# mutation -> (what it leaves out, the scenarios each of which must catch it, the invariant that must fall)
MUTATIONS = {
    "P-not-synced": ("the log is not synced with P", (APP_G,), "I3"),
    "log-name-not-synced": ("the log's name and its directory's are not synced before it decides", (APP_G,), "I"),
    "S-not-synced": ("S is not synced before the space is made", ("OPEN OUTPUT of a file that exists",), "I3"),
    "no-space": ("the records are written with no space made before", (APP_H,), "I"),
    "space-not-synced": ("X may be durable before the space is", (APP_G,), "I"),
    "X-not-synced": ("the tag may be overwritten before X is durable; the redo asks the content", (APP_1,), "I"),
    "ignore-X": ("the redo asks the tag and the content, never X", (APP_1,), "I"),
    "overwrite-changed": ("the redo writes over a record another program changed", ("append, then the record is rewritten",), "I"),
    "give-back-untold": ("the space is cut off with no unit V", (APP_1,), "I"),
    "act-on-the-cache": ("the entry step acts on a log it did not sync first", (APP_1,), "I"),
    "before-not-synced": ("what the file held is not durable before the decision", ("rewrite and append", "OPEN OUTPUT of a file that exists", "append, the file ends in an open line"), "I"),
    "give-back-late": ("a later attempt gives space back that others may have reached", ("append, then the record is rewritten",), "I"),
    "data-not-synced": ("the log is forgotten before the data is synced", (APP_G,), "I3"),
    "rewrite-blindly": ("W is written whatever stands there", ("rewrite and append",), "I2"),
    "rewrite-forgotten-early": ("Z is not synced after a REWRITE", ("two entry steps at once",), "I2"),
    "rewrite-unlocked": ("the redo of a REWRITE does not hold the record", ("rewrite and append",), "I2"),
    "cut-others": ("OPEN OUTPUT's cut takes records that others wrote behind the old content", ("OPEN OUTPUT of a file that exists",), "I2"),
    "cut-not-synced": ("S may be durable before the cut is", ("OPEN OUTPUT of a file that exists",), "I"),
    "no-identity-check": ("the redo asks the path only", ("append, then a tool", "creation, then a tool"), "I4"),
    "identity-by-number": ("a file is known by its number alone", ("DELETE FILE, a new file with the number", "creation, then a tool"), "I4"),
    "remove-nonempty": ("the created file is removed whatever it holds", ("creation",), "I2"),
    "remove-while-open": ("the created file is removed while another program has it open", ("creation", "creation, ROLLBACK"), "I2"),
    "remove-not-synced": ("the log of a DELETE FILE is forgotten before the removal is durable", ("DELETE FILE",), "I3"),
    "created-name-not-synced": ("the COMMIT is decided before the created file's name is durable", ("creation beside another's lock directory",), "I3"),
    "ignore-live-owner": ("the entry step does not ask whether the owner lives", ("a second transaction on the file", "two entry steps at once"), "L"),
    "no-settle-lock": ("two entry steps may run at once", ("two entry steps at once",), "I"),
    "refused-sync-ignored": ("the refused deciding unit is left in the log and the COMMIT reported as failed", (APP_G,), "I"),
    "decide-not-synced-first": ("the decide file is not durable before the first P", ("two plain files",), "I3"),
    "decision-not-synced": ("files are changed before the decision is synced", ("two plain files",), "I3"),
    "prepare-not-synced": ("the decision is made before a keyed participant is prepared", ("a plain and a keyed file",), "I3"),
    "Z-not-synced": ("the decide file goes before every log's end is durable", ("two plain files",), "I3"),
    "decide-removed-early": ("the first participant that is settled removes the decide file", ("two plain files", "two keyed files"), "I3"),
    "missing-means-undecided": ("a decide file that is not there means: not decided", ("two files, the first out of reach",), "I3"),
    "store-not-marked": ("the keyed file does not say that it will be replaced", ("OPEN OUTPUT of a keyed file",), "I"),
    "store-head-kept": ("pages are copied under the old head", ("OPEN OUTPUT of a keyed file",), "I"),
}

# What the protocol does not give: each must be seen to fail, so that the text states what is so. name -> (scenario, expected)
LIMITS = {
    "a record set back to its old value while the COMMIT was unfinished": (
        Scenario("limit: set back", [("RW", "F", 0, "b1"), END], {"O sets it back": ev_rewrite(H, 0, "c1")}, handle=True, budget=(1, 1, 2)), "I2"),
    "binary zeros written by another between S and the space": (
        Scenario("limit: zeros", [W1, END], {"O writes zeros": ev_append(H, "Z")}, handle=True, budget=(1, 1, 2)), "I2"),
    "a transaction of one empty line beside another's empty line": (
        Scenario("limit: one byte", [("W", "F", ""), END], {"O writes an empty line": ev_append(H, "")}, handle=True, kind="line", budget=(1, 1, 2)), "I"),
    "OPEN OUTPUT unfinished and the old content changed by another name": (
        Scenario("limit: replaced and changed", [("OO", "F"), W1, END], {"G rewrites 0": ev_rewrite(G, 0, "q1"), "G rewrites 1": ev_rewrite(G, 1, "q2")}, links=LINK, budget=(1, 2, 2)), "I3"),
}

# The design's first two rules for the appended records: each must be seen to fail (scenario, expected).
FIRST_RULES = {"search": ((APP_H, "I"), (APP_1, "I"), (APP_L, "I")), "continue": ((APP_H, "I"), (APP_1, "I"), (APP_L, "I"))}

SCENARIOS.append(Scenario("append, a refusal in the space", [W1, W2, END], {"G writes o1": ev_append(G, "o1")}, links=LINK, budget=(2, 1, 1)))
BY_NAME[SCENARIOS[-1].name] = SCENARIOS[-1]


# ----------------------------------------------------------------------------------------------------------------------
# Running it
# ----------------------------------------------------------------------------------------------------------------------
def job(task):
    """One search in a worker process: (kind, name, scenario, budget) -> (task, states, runs, violation, lock edges, seconds)."""
    global MUT, RULE
    kind, name, scenario, budget = task
    MUT, RULE = frozenset({name} if kind == "mutation" else ()), name if kind == "rule" else "reserve"
    EDGES.clear()
    t0 = time.time()
    sc = LIMITS[name][0] if kind == "limit" else BY_NAME[scenario]
    states, runs, bad = explore(sc, budget)
    return task, states, runs, bad, set(EDGES), time.time() - t0


def cycle(edges):
    """A cycle in the lock order, or None."""
    after = {}
    for a, b in edges:
        after.setdefault(a, set()).add(b)

    def walk(node, way):
        if node in way:
            return way[way.index(node):] + [node]
        return next((c for n in after.get(node, ()) if (c := walk(n, way + [node]))), None)
    return next((c for a in after if (c := walk(a, []))), None)


def run_tasks(tasks, processes, verbose):
    failures, edges, states, runs = 0, set(), 0, 0
    with multiprocessing.Pool(processes) as pool:
        for (kind, name, scenario, _), s, r, bad, e, secs in pool.imap_unordered(job, tasks):
            states, runs = states + s, runs + r
            if kind == "scenario":
                edges |= e
                ok = bad is None
                line = f"{'OK   ' if ok else 'FAIL '} {scenario}: {s:,} states, {r:,} runs, {secs:.1f} s" + ("" if ok else f"\n      {bad}")
            else:
                want = MUTATIONS[name][2] if kind == "mutation" else LIMITS[name][1] if kind == "limit" else dict(FIRST_RULES[name])[scenario]
                ok = bad is not None and bad.startswith(want)
                line = f"{'RED  ' if ok else 'FAIL '} {kind} {name}" + (f" on '{scenario}'" if scenario else "") + f" ({secs:.1f} s): {bad or 'nothing found'}"
            failures += not ok
            if verbose or not ok:
                print(line, flush=True)
    if c := cycle(edges):
        failures += 1
        print("FAIL  L: the locks can be waited for in a circle: " + " > ".join(c))
    elif edges:
        print("locks held > waited for: " + ", ".join(f"{a} > {b}" for a, b in sorted(edges)))
    print(f"{len(tasks)} searches, {states:,} states, {runs:,} runs")
    return failures


def costs():
    """Count the operations of the COMMIT of each program, with no fault."""
    global CUR, KIND, CTL
    for sc in SCENARIOS:
        CUR, KIND = sc, sc.kind
        w = sc.start((0, 0, 0))
        nth = 0
        while w.A is not None:
            stmt = sc.program[w.A[0]]
            CTL = Ctl()
            CTL.log = []
            statement(w)
            if stmt[0] in ("CM", "END"):
                nth += 1
                syncs = [x for x in CTL.log if x.startswith("sync")]
                print(f"{sc.name}, COMMIT {nth}: {sum(1 for x in syncs if not x.startswith('syncdir'))} syncs of files, "
                      f"{sum(1 for x in syncs if x.startswith('syncdir'))} of directories: {', '.join(syncs)}")


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    ap.add_argument("--self-test", action="store_true", help="every scenario, mutation and known limit with the routine budgets")
    ap.add_argument("--deep", action="store_true", help="every scenario with the larger budgets")
    ap.add_argument("--scenario", help="one scenario by name (or part of it)")
    ap.add_argument("--budget", help="faults,events,entry steps for --scenario")
    ap.add_argument("--mutation", choices=sorted(MUTATIONS), help="one mutation over its scenarios")
    ap.add_argument("--rule", choices=sorted(FIRST_RULES), help="one of the design's first rules for the appended records")
    ap.add_argument("--costs", action="store_true", help="count the syncs of each COMMIT")
    ap.add_argument("--list", action="store_true", help="name the scenarios and mutations")
    ap.add_argument("--processes", type=int, default=4)
    args = ap.parse_args(argv)
    t0 = time.time()
    scenarios = [("scenario", "", s.name, s.deep if args.deep else s.budget) for s in SCENARIOS]
    mutations = [("mutation", m, s, None) for m, (_, ss, _) in MUTATIONS.items() for s in ss]
    rules = [("rule", r, s, None) for r, ss in FIRST_RULES.items() for s, _ in ss]
    if args.list:
        print("\n".join([s.name for s in SCENARIOS] + [f"mutation {m}: {v[0]}" for m, v in MUTATIONS.items()] + [f"limit: {x}" for x in LIMITS]))
        return 0
    if args.costs:
        costs()
        return 0
    if args.scenario:
        budget = tuple(map(int, args.budget.split(","))) if args.budget else None
        tasks = [(k, n, s, budget or b) for k, n, s, b in scenarios if args.scenario in s]
    elif args.mutation:
        tasks = [t for t in mutations if t[1] == args.mutation]
    elif args.rule:
        tasks = [t for t in rules if t[1] == args.rule]
    elif args.deep:
        tasks = scenarios
    elif args.self_test:
        tasks = scenarios + mutations + rules + [("limit", x, "", None) for x in LIMITS]
    else:
        ap.print_help()
        return 2
    failures = run_tasks(tasks, args.processes, verbose=True) if tasks else 1
    print(f"=== COMMIT MODEL: {'GREEN' if not failures else f'RED ({failures})'} in {time.time() - t0:.1f}s ===")
    return 0 if not failures else 1


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
