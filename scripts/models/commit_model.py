#!/usr/bin/env python3
"""commit_model.py: the executable model of transactions on plain files by deferred changes, and of one COMMIT over several
files (design: transactions on plain files by deferred changes, with its amendments; "design 9" below is a section of that text).

    python scripts/models/commit_model.py --self-test      # every scenario, every mutation, the known limits
    python scripts/models/commit_model.py --deep           # larger budgets of faults and events (run once per change of the protocol)
    python scripts/models/commit_model.py --scenario NAME  # one scenario; --list names them
    python scripts/models/commit_model.py --mutation NAME  # one mutation over the scenarios that must catch it
    python scripts/models/commit_model.py --costs          # the operations and syncs of a COMMIT, counted

THE PROTOCOL in short. The changes of a transaction stay in memory until its COMMIT. A file has one log beside it, shared by all run
units. A COMMIT writes one section into the log and syncs it: that is the decision, and the only sync of a COMMIT on one file.
Then it writes the file, unsynced. A kill loses nothing, because the system's cache survives it; after a power failure (the boot's
number tells) every section since the last checkpoint is compared with the file, place by place, and done again where it is missing.

WHAT IT DOES. It is a search of states, not a list of runs. A STATE is everything that outlives an operation: each file's
durable cells, its cached cells and the writes between the two, the names and which of them are durable, the logs, the
host's locks, who lives, and the oracle. From a state it runs every enabled ACTION (the next statement of run unit
A, an entry step, a statement of a program outside any transaction, a second run unit's COMMIT, another tool) with every plan of
faults and events the scenario's budget allows: at any host operation of the action the process DIES, the operation is REFUSED (a
refused sync also forgets what it was to bring to the medium), a write is done in PART, the POWER fails (every choice of the writes
and names that were not synced, see "Bounds"), or another actor's event runs. The states that result are searched in turn; one seen
before is not searched again. In every state a fault-free entry step on every name is run on a copy, and the invariants are asked.
So a second death inside the entry step that repairs a first one, and another program's record between the two, are ordinary paths.

THE INVARIANTS (design 9)
  I1  no byte of an undecided transaction is ever in a data file (asked at every write);
  I2  a record whose WRITE or REWRITE answered '00' outside a transaction is in the file exactly once, as it was written, and no
      statement reaches another record than the one it means;
  I3  after the entry step on every participant a decided transaction is in all of them, once, and an undecided one in none,
      and nothing else of a transaction is left there (no reserved space, no part of a record);
  I4  a file another tool put at the path is never written, cut or removed (asked at every operation);
  I5  the entry step run again changes nothing; killed anywhere and run again, it ends in a state that holds I1 to I6;
  I6  each transaction's appended records are in its order and no two writers' records overlap;
  L   the order of the locks has no cycle, no lock is waited for that nobody will give back, and another's entry step leaves
      a live transaction's log and file alone.
What the protocol does not give is in LIMITS: each is a search that must find the violation.

THE CELLS. A record is two cells: first and last part of a fixed-length record, or a character and the line end; with a length word,
two cells more. Two cells are enough to tear a record and to shift everything behind a tear. '0' is a part that holds binary zeros,
'#...' the tag of a space or the mark behind an old content.

BOUNDS. One run unit A with up to three transactions in up to two plain files and up to two keyed files; a second run unit's whole
transactions, one of which may die with its COMMIT decided and have its other file ask in the middle of A's section; programs outside a transaction (by a handle that was open before, or by another name); one entry step
beside another; tools. Faults, events and entry steps per scenario stand with the scenario (budget, deep), in any
order and at any operation. The power failure tries every subset of a file's unsynced writes when there are at most six, else all, none, every
prefix, every single loss and every single survivor; for names, every point of each name's own history; across files the
product, or every pair of files against all kept and all lost where the product passes 4,096. A write is atomic (the appends are
made of one-cell writes, so a kill inside a write is a kill between two), but the write that extends a file may leave its
length without its bytes (zeros). A keyed store is one value with the crash guarantee its own design gives it. A unit of the log
that is lost ends the log there. NOT in the model: locks that outlive their process or go before it does, a host without the
append byte, tools that write into a file, how one run unit tells another that its sync was refused, a volume of another machine.
"""
from __future__ import annotations

import argparse
import itertools
import multiprocessing
import sys
import time
import traceback
from collections import Counter
from pathlib import Path
sys.path.append(str(Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

ZERO, NL = "0", "\n"
MUT: frozenset = frozenset()      # the mutations in force
KIND = "fixed"                    # fixed | line | var (records with a length word)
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


class Part(Exception):
    pass


class Blocked(Exception):
    """The actor waits for a lock a live process holds: it runs after the holder, which is another path of the search."""


# ----------------------------------------------------------------------------------------------------------------------
# The controller of one run: which operation is faulted, or at which one another actor's event runs
# ----------------------------------------------------------------------------------------------------------------------
class Ctl:
    __slots__ = ("n", "plan", "off", "log", "spaces", "blocked")

    def __init__(self, plan=(), off=False):
        self.n, self.plan, self.off, self.log = 0, {at: (kind, event) for at, kind, event in plan}, off, None
        self.spaces, self.blocked = [], False


CTL = Ctl()


def tick(w, what):
    c = CTL
    if c.off:
        return
    c.n += 1
    if what == "write space":
        c.spaces.append(c.n)
    if c.log is not None:
        c.log.append(what)
    if c.n not in c.plan:
        return
    kind, event = c.plan[c.n]
    if kind == "die":
        raise Died()
    if kind == "power":
        raise Power()
    if kind == "refuse":
        raise Refused()
    if kind == "part":
        raise Part()
    saved = w.snap()
    c.off = True
    try:
        CUR.events[event](w)
    except Blocked:
        c.blocked = True
        w.restore(saved)
    finally:
        c.off = False


# ----------------------------------------------------------------------------------------------------------------------
# The world
# ----------------------------------------------------------------------------------------------------------------------
def overlay(cells, op):
    """A data file's cells after one operation: ('l', length) or ('w', offset, cells, tag)."""
    if op[0] == "recut":
        return (ZERO,) * op[1]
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


def lock_class(name):
    """Locks of one kind are one node of the order; the logs are taken in the order of their files, so each is its own."""
    return name.replace(":", " ") if name.startswith(("log:", "append:")) else name.split(":")[0]


FIELDS = ("ino", "names", "dnames", "np", "locks", "hnd", "tx", "ch", "out", "rew", "exc", "A", "nuid", "flags", "bud", "boot", "gone", "pos", "B")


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
        self.boot, self.gone, self.pos, self.B = 0, frozenset(), None, None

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
        t, n, b, dur, pend, cache, m = self.ino[uid]
        if uid in self.gone:                                     # a sync was refused before: only what was written since then arrives
            dur = self.arrived(t, dur, pend)
            self.gone -= {uid} if dur == cache else set()
        else:
            dur = cache
        self.ino[uid] = (t, n, b, dur, (), cache, m)

    @staticmethod
    def arrived(typ, dur, ops):
        for op in ops:
            dur = overlay(dur, op) if typ == "d" else overlay_units(dur, op)
        return dur

    def forget(self, uid):
        """A sync was refused: what it was to bring to the medium counts as clean from now on, and is nowhere (Linux). What others wrote
        outside a transaction is let through: they are told of their own losses, if at all, by nobody here."""
        t, n, b, dur, pend, cache, m = self.ino[uid]
        if t not in "du":
            return
        dur = self.arrived(t, dur, [op for op in pend if op[-1] in ("O", "RW", "N") or op[0] == "recut"] if t == "d" else ())
        self.ino[uid] = (t, n, b, dur, (), cache, m)
        self.gone = self.gone - {uid} | ({uid} if dur != cache else set())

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
                EDGES.add((lock_class(held), lock_class(name)))
        if h is not None:
            raise Blocked()
        self.locks[name] = who

    def unlock(self, name, who):
        if self.locks.get(name) == who:
            del self.locks[name]

    def kill(self, who):
        self.pos = None if who == "O" else self.pos
        self.B = None if who == "B" else self.B
        """The process is gone: its locks and handles are free, what it wrote stays in the cache."""
        self.locks = {n: h for n, h in self.locks.items() if h not in (who, "space")}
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
    if w.ino[uid][6] == "tool" and not any(uid in c["home"] for t, c in w.ch.items() if tid in (t, "R")):
        raise Violation("I4: a file another tool put at the path is written or cut")


def p_write(w, uid, off, cells, tid, tag=""):
    try:
        tick(w, "write space" if tag == "R" and len(cells) == 2 else "write data")
    except Part:                                                 # the disk was full in the middle of it
        w.op(uid, ("w", off, cells[:1], tag))
        raise Refused()
    guard(w, uid, tid)
    w.op(uid, ("w", off, cells, tag))
    if uid in w.exc:
        w.exc[uid] = tuple(i for i in w.exc[uid] if not off <= i < off + len(cells))


def p_len(w, uid, n, tid):
    tick(w, "setlen data")
    guard(w, uid, tid)
    w.op(uid, ("l", n))
    w.exc[uid] = tuple(i for i in w.exc.get(uid, ()) if i < n)


def p_sync(w, uid, what):
    try:
        tick(w, "sync " + what)
    except Refused:
        w.forget(uid)
        raise
    w.flush(uid)


def s_log(w, lg, what):
    """The sync of a log. After a refused one every unit is written again first, the same bytes."""
    if lg in w.gone and "no-second-write" not in MUT:
        units = w.ino[lg][5]
        tick(w, "write log again")
        w.op(lg, ("c", len(units)))
        for i, u in enumerate(units):
            w.op(lg, ("a", i, u))
    p_sync(w, lg, what)


def s_data(w, uid, lg, what):
    """The sync of a data file. After a refused one everything the log has of it since the last K is written again first, as it stands."""
    if uid in w.gone and "no-second-write" not in MUT:
        spans = []
        for s in read_log(w, lg).secs:
            if s.T is not None:
                spans.append((s.T, s.T + 2))                     # the mark
            if s.S is not None and (not s.V or "given-back-again" in MUT):   # a space given back is somebody else's
                spans.append((s.S[0], s.S[0] + s.S[2]))
            if s.O is not None:
                spans.append((s.O[0], s.O[0] + len(s.O[1])))
            spans += [(off, off + len(after)) for off, _, after in s.W]
        tick(w, "write data again")
        c, last = w.cells(uid), read_log(w, lg).last
        if last is not None and last.T is not None and "#m" in w.ino[uid][3] and "#m" not in c:
            t, n, b, dur, pend, cache, m = w.ino[uid]            # the cut is among what was refused: the length is written again, what was behind it does not show
            w.ino[uid] = (t, n, b, dur, (("recut", len(c)),) + pend, cache, m)
        w.op(uid, ("l", len(c)))
        for a, b in spans:
            if c[a:b]:
                w.op(uid, ("w", a, c[a:b], "again"))
    p_sync(w, uid, what)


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
def frame(cells, at):
    """Where the record that begins at `at` ends by its length word, or `at` when there is none. (Records with a length word: the word is two
    cells, and the second is zero as in every small number.)"""
    c = cells[at] if at < len(cells) else ZERO
    return at + 2 + int(c[1:]) if c[0] == "[" else at


def rec(token):
    if KIND == "line":
        return (token + "<", token + ">", NL) if token else (NL,)
    if KIND == "var":
        body = {"+": (token + "<", token + "=", token + ">"), "Z": (ZERO, ZERO)}.get(token[0]) or (token + "<", ZERO if token[-1] == "0" else token + ">")
        return (f"[{len(body)}", ZERO) + body
    if token[0] == "=":                                          # the record of token[1:] with its last field set to binary zero
        return token[1:] + "<", ZERO
    if token[0] == "0":
        return ZERO, token + ">"
    return (ZERO, ZERO) if token == "Z" else (token + "<", ZERO if token[-1] == "0" else token + ">")


def lead_for(cells):
    """What a file whose last record is not whole is owed before another follows. Every writer keeps this, in a transaction or not."""
    if KIND == "line":
        return (NL,) if cells and cells[-1] != NL else ()
    if KIND == "var":
        return ()                                                # nothing completes one: it is cut off
    return (ZERO,) * (len(cells) % 2)                            # a record of a fixed length begins at a multiple of it


def whole_end(cells):
    """Where the walk along the length words leaves the last record that is whole."""
    at = 0
    while at < (n := frame(cells, at)) <= len(cells):
        at = n
    return at


def ends_whole(cells):
    """Whether the walk along the length words comes out at the end of the file."""
    return whole_end(cells) == len(cells)


def cut_unfinished(w, who, uid, lg, damaged_is_refused=True):
    """A record with a length word that another program did not finish stands at the end: nobody finds what comes behind it. The append byte is held, so its writer is dead."""
    c = w.cells(uid)
    if KIND != "var" or ends_whole(c) or "leave-the-unfinished" in MUT:
        return
    at = whole_end(c)
    if c[at][0] != "[":                                          # no head of a record
        if damaged_is_refused:
            raise Refused()
        return
    p_len(w, uid, at, "R")
    s_data(w, uid, lg, "data (an unfinished record is cut)")


def show(cells):
    return " ".join("\\n" if c == NL else c for c in cells)


def tokens_of(cells, excused=(), theirs=()):
    """The records of the file; a Violation for a cell that belongs to none. excused: cells another program lost itself."""
    out = []
    if KIND == "line":
        cur, lost = "", False
        for i, c in enumerate(cells + (NL,) if cells and cells[-1] != NL else cells):
            if c == NL and i in excused:
                continue
            if c == NL:
                if cur[:1] in "ab" and cur and lost and cur.split("<")[0] not in theirs:
                    raise Violation(f"I3: a hole stands in the line of a transaction's record: {show(cells)}")
                half = cur.split("<")[0]
                if not cur and lost:                             # nothing but another's lost cells: no record, or an empty line behind them
                    out.append("~")
                else:
                    out.append(half if cur == half + "<" + half + ">" else cur)
                cur, lost = "", False
            elif c == ZERO or c[0] == "#":
                if i not in excused:
                    raise Violation(f"I3: reserved space is left in the file: {show(cells)}")
                lost = True
            else:
                cur += c
        return out
    if KIND == "var":
        i = 0
        while i < len(cells):
            j = frame(cells, i)
            if i in excused and cells[i] == ZERO:
                i += 1
                continue
            if j > len(cells):
                break                                            # an unfinished record: a READ ends before it
            t = "Z" if cells[i + 2:j] == (ZERO, ZERO) else cells[i + 2][:-1] if i + 2 < min(j, len(cells)) else ""
            if not t or cells[i:j] != rec(t):
                raise Violation(f"I3: not a record at cell {i}: {show(cells)}")
            out.append(t)
            i = j
        return out
    i = 0
    while i < len(cells):
        a, b = cells[i], cells[i + 1] if i + 1 < len(cells) else ""
        if i in excused and a == ZERO and not (b[:1] == "0" and b[-1:] == ">"):
            i += 1
            continue
        if a == ZERO and b == ZERO:
            out.append("Z")
        elif a[-1] == "<" and b == rec(a[:-1])[1]:
            out.append(a[:-1])
        elif a == ZERO and b[:1] == "0" and b[-1] == ">":
            out.append(b[:-1])
        elif a[-1] == "<" and b == ZERO:
            out.append("=" + a[:-1])
        else:
            raise Violation(f"I3: not a record at cell {i}: {show(cells)}")
        i += 2
    return out


def slot_off(slot):
    return slot * 2


# ----------------------------------------------------------------------------------------------------------------------
# The log of a file: D(F)/log, one for all run units that reach the file by this name. Its units in the model:
#   G identity, base            the first: whose log it is; the file's first `base` cells were on the medium then
#   SEC section                 one COMMIT, written whole and in one go (a torn one is no unit)
#   PART, then SEC              the same in two writes, in the scenarios where others look at the log meanwhile (Scenario.in_parts)
#   S, X, V, v                  the space of the last section: its place, made, given back, given back for good
#   m, O                        OPEN OUTPUT: the mark behind the old content is on the medium; others' records found behind it
#   C, U, Y                     the first participant's answer, committed or not; everything is written to the file
#   K base                      everything before is finished and on the medium
# ----------------------------------------------------------------------------------------------------------------------
class Sec:
    """One COMMIT's changes of one file, and what the units after it say was done about them."""
    __slots__ = ("tid", "boot", "T", "D", "N", "A", "W", "O", "co", "parts", "S", "X", "V", "Y", "m", "C", "U", "v", "late")

    def __init__(self, u):
        _, self.tid, self.boot, self.T, self.D, self.N, self.A, self.W, self.O, self.S, self.co, self.parts = u
        self.X = self.V = self.Y = self.m = self.C = self.U = self.v = False
        self.late = ()                                           # records of others found behind replaced content: they follow the list

    def list(self):
        return self.A + self.late


def whole(units):
    """The units a reader takes: up to the first that is missing or was never finished. A PART is nothing without its SEC right behind it."""
    for i, u in enumerate(units):
        if u[0] == "HOLE" or (u[0] == "PART" and (units[i + 1:i + 2] or (HOLE,))[0][:2] != ("SEC", u[1])):
            return units[:i]
    return units


class Log:
    """What a reader makes of a log: the sections since the last K."""

    def __init__(self, units):
        self.ident, self.base, self.secs, self.count = None, 0, [], 0
        for u in whole(units):
            k = u[0]
            if k == "G":
                self.ident, self.base = u[1], u[2]
            elif k == "PART":
                pass
            elif k == "K":
                self.base, self.secs = u[1], []
            elif k == "SEC":
                if u[1] == "R":                                  # the medium held everything but what this one says
                    self.base, self.secs = u[8][0], []
                self.secs.append(Sec(u))
                self.count += 1
            elif k == "S":
                self.secs[-1].S, self.secs[-1].X, self.secs[-1].V, self.secs[-1].v = u[1], False, False, False
                self.count += 1
            elif k == "O":                                       # others' records behind the old content; the mark gets a new place, the space none yet
                last = self.secs[-1]
                last.late, last.T, last.S, last.m, last.X, last.V = last.late + u[1], u[2], None, False, False, False
            elif k in "XV":                                      # the last of the two counts
                self.secs[-1].X, self.secs[-1].V, self.secs[-1].v = k == "X", k == "V", False
                if "V-beats-X" in MUT and k == "X" and any(x[0] == "V" for x in units):
                    self.secs[-1].V = True
            else:
                setattr(self.secs[-1], k, True)

    @property
    def last(self):
        return self.secs[-1] if self.secs else None

    def known(self):
        """The end of what the medium or this log holds of the file."""
        end = self.base
        for s in self.secs:
            if not s.U:
                end = s.S[0] + s.S[2] if s.S else 0 if s.T is not None else end if s.O is None else s.O[0] + len(s.O[1])
        return end


def read_log(w, lg):
    return Log(w.ino[lg][5])


def ident(w, uid):
    """What the host tells of a file: its number and its birth. A number alone is given again to the next file."""
    return (w.ino[uid][1],) if "identity-by-number" in MUT else w.ino[uid][1:3]


def app(uid):
    return f"append:{uid}"


def dpath(path):
    return "D:" + path


def log_path(w, path, uid):
    """A log belongs to a file, not to a path: a run unit that still has a file open which another tool has moved away keeps its own."""
    return dpath(path) + "/log-" + ".".join(map(str, ident(w, uid)))


def logs_in(w, path):
    return [(p, w.names[p]) for p in w.listdir(dpath(path)) if "/log-" in p]


# ----------------------------------------------------------------------------------------------------------------------
# One section into the file, the first time or again after its owner died (the machine is still up: the cache tells the truth)
# ----------------------------------------------------------------------------------------------------------------------
def tag_of(body, s):
    """The bytes that make the space: random ones and the true last byte, so that a writer behind them sees an ended line. A list of one
    byte has no room for both: there it is a byte that is not the true one, and a writer behind it asks first (ev_append)."""
    if "one-byte-true" in MUT and len(body) == 1:
        return body
    return (f"#{s[3]}", body[-1]) if len(body) > 1 else (f"#{s[3]}",)


def tag_stands(c, end, tag):
    return len(c) >= end and c[end - len(tag)] == tag[0]


def body_of(sec):
    return sec.S[1] + tuple([b for r in sec.list() for b in r])


def measure(w, uid, records, n):
    """Where the space will be: (offset, the line end an open last line is owed, the length of both, the tag's number)."""
    c = w.cells(uid)
    lead = lead_for(c)
    return (len(c), lead, len(lead) + sum(map(len, records)), n)


def torn_space(c, sec, tag):
    """The write that makes the space was done in part (a full disk): the file ends inside the tag. Only the tag's bytes and zeros are cut."""
    end = sec.S[0] + sec.S[2]
    return "keep-the-torn-space" not in MUT and len(tag) == 2 and len(c) == end - 1 and c[-1] == tag[0]


def is_made(c, sec, body, tag):
    """Whether the space was made in this file: the question on which everything rests."""
    start, end = sec.S[0], sec.S[0] + sec.S[2]
    if tag_stands(c, end, tag) and tag[0] != body[-1]:
        return True                                              # the tag is there
    if sec.V:
        return False                                             # it was given back, and the tag with it
    if sec.X and "ignore-X" not in MUT:
        return True                                              # it was made, whatever became of it
    if len(c) < end:
        return False
    return c[start:end] == body if tag == body or "ignore-X" in MUT else False


def mark_of(sec):
    """What is written behind the old content before it is cut away: random bytes that nobody else writes."""
    return ("#m", NL if KIND == "line" else "#m")


def is_cut(c, sec):
    """Whether the old content is gone: the mark was on the medium before the cut began (m), and it is not there."""
    return sec.m and c[sec.T:sec.T + 2] != mark_of(sec)


def remove_old(w, uid, lg, tid):
    """OPEN OUTPUT's COMMIT takes the old content away. A witness of the cut that no REWRITE, no append and no equal record can imitate:
    the mark. What stands behind it, or where it should stand, is what others appended after the decision (the owner is dead): it joins the list."""
    while True:
        sec, c = read_log(w, lg).last, w.cells(uid)
        at, mark = sec.T, mark_of(sec)
        have, behind = c[at:at + 2], ()
        if have == mark[:1]:                                     # written in part, and nothing behind it
            p_len(w, uid, at, tid)
            continue
        if have in (mark, (mark[0], ZERO)) or (sec.boot != w.boot and all(b in (ZERO, m) for b, m in zip(have, mark))):   # the power took its bytes
            behind = c[at + 2:]
            if KIND == "line" and have and have[-1] != NL and behind[:1] == (NL,):
                behind = behind[1:]                              # the line end that another writer owed the unfinished mark
        elif len(c) > at:
            behind = c[at:]
        if behind and "cut-others" not in MUT:
            if "others-not-durable" not in MUT:
                s_data(w, uid, lg, "data (others')")             # whoever appends after a power failure comes behind them, not in their place
            p_unit(w, lg, ("O", split(behind), len(c)))
            s_log(w, lg, "log (O)")
            continue
        break
    if "no-mark" not in MUT:
        if have != mark:
            try:
                p_write(w, uid, at, mark, tid, "R")
            except Refused:
                if w.cells(uid)[at:] == mark[:1]:
                    p_len(w, uid, at, tid)
                raise
        if "mark-not-synced" not in MUT:
            s_data(w, uid, lg, "data (mark)")
    p_unit(w, lg, ("m",))
    if "m-not-synced" not in MUT:
        s_log(w, lg, "log (mark)")
    p_len(w, uid, 0, tid)
    w.flags = frozenset(f for f in w.flags if not f.startswith(f"since:{uid}:")) | {f"cut:{uid}", f"since:{uid}:{w.nuid}"}   # the oracle: records read before are of the old content
    if "cut-not-synced" not in MUT:
        s_data(w, uid, lg, "data (cut)")


def out_note(path, tid):
    """Made by the OPEN OUTPUT, before anybody else can open the file: who opens it from then on keeps a handle of this note, and asks it
    whether the content was replaced since. Nobody has the file open at an OPEN OUTPUT, so an open file meets one replacement at most."""
    return f"{dpath(path)}/out-{tid}"


def replaced(w, note):
    return note is not None and ("R",) in w.ino[note][5]


def apply_plain(w, who, path, uid, lg, first):
    """first: the owner's COMMIT, under the hold in which S was measured. The log's lock and the append byte are held."""
    sec = read_log(w, lg).last
    tid = sec.tid
    if sec.D:
        p_remove(w, path, tid, only=uid)
        return "ok"
    if sec.T is not None and not is_cut(w.cells(uid), sec):
        remove_old(w, uid, lg, tid)
        sec, first = read_log(w, lg).last, True
    if sec.T is not None and sec.S is None and sec.list():
        p_unit(w, lg, ("S", measure(w, uid, sec.list(), read_log(w, lg).count)))
        if "S-not-synced" not in MUT:
            s_log(w, lg, "log (S)")
        sec, first = read_log(w, lg).last, True
    if sec.S is not None:
        body = body_of(sec)
        made = not first and is_made(w.cells(uid), sec, body, tag_of(body, sec.S))
        if not made and not first:                               # nothing of it is in the file: measure again, others may have written
            if torn_space(w.cells(uid), sec, tag_of(body, sec.S)):
                p_len(w, uid, sec.S[0], tid)
            cut_unfinished(w, who, uid, lg)
            s_data(w, uid, lg, "data (before the new space)")
            p_unit(w, lg, ("S", measure(w, uid, sec.list(), read_log(w, lg).count)))
            if "S-not-synced" not in MUT:
                s_log(w, lg, "log (S again)")
            sec = read_log(w, lg).last
            body = body_of(sec)
        bring(w, uid, lg, sec, body, tag_of(body, sec.S), made)
    for off, before, after in sec.W:
        lock = f"rec:{uid}:{off // 2}"
        mine = w.locks.get(lock) == who
        if "rewrite-unlocked" not in MUT:                        # its owner has it; the others ask, so that the look and the write are one
            w.lock(lock, who, bounded=True)
        have = w.cells(uid)[off:off + len(after)]
        if have == before or (have != after and "rewrite-blindly" in MUT):
            p_write(w, uid, off, after, tid, "W")
        if not mine:
            w.unlock(lock, who)
    return "ok"


def bring(w, uid, lg, sec, body, tag, made):
    """Reserve the space, then complete it in place."""
    start, end = sec.S[0], sec.S[0] + sec.S[2]
    slots, at, looked = [], start, False
    for r in ([sec.S[1]] if sec.S[1] else []) + list(sec.list()):
        slots.append((at, r))
        at += len(r)
    try:
        c = w.cells(uid)
        torn = made and len(tag) == 2 and tag_stands(c, end, tag) and c[end - 1] != tag[1] and "torn-tag-kept" not in MUT
        if torn or (not made and "no-space" not in MUT):         # torn: made in part, and another writer filled it up with zeros: the tag is written whole
            p_write(w, uid, end - len(tag), tag, sec.tid, "R")
        if not sec.X or sec.V:
            p_unit(w, lg, ("X",))
        todo, looked = slots, True
        if made and "overwrite-completed" not in MUT:            # completed front to back: what stands before the last byte written was whole once
            c = w.cells(uid)
            done = [i for i, (at, r) in enumerate(slots) if any(b != ZERO and b != tag[0] and at + j < end - len(tag) for j, b in enumerate(c[at:at + len(r)]))]
            todo = slots[done[-1] if done else 0:] if tag_stands(c, end, tag) else []
        for at, r in todo:                                      # front to back, the tag last
            have = w.cells(uid)[at:at + len(r)]
            if have == r or len(have) < len(r):
                continue                                         # there, or cut off by somebody since
            if "overwrite-changed" not in MUT and any(b != m and b != ZERO and b != tag[0] for b, m in zip(have, r)):
                continue                                         # another program changed the record since
            lock = f"rec:{uid}:{at // 2}"
            mine = w.locks.get(lock) is None
            w.locks.setdefault(lock, "space")                    # held from the look to the last byte; the owner's first time needs no lock:
            try:                                                 # nobody can hold a record that is not there yet
                for i, b in enumerate(r):
                    if have[i] != b:
                        p_write(w, uid, at + i, (b,), sec.tid)
            finally:
                if mine:
                    w.locks.pop(lock, None)
        for at, r in slots:
            excuse(w, uid, at, r)
    except Refused:
        slots = slots if looked or "looked-at-late" not in MUT else []
        held = [f"rec:{uid}:{at // 2}" for at, _ in slots]
        free = "give-back-unlocked" in MUT or all(w.locks.get(n, "") in ("", "A", "B") for n in held)
        for n in held if free and "give-back-unlocked" not in MUT else ():   # nobody rewrites a record of the space from the look to the cut
            w.locks.setdefault(n, "space")
        c = w.cells(uid)
        changed = any(b != m and b != ZERO and b != tag[0] for at, r in slots for b, m in zip(c[at:at + len(r)], r)) and "give-back-unlocked" not in MUT
        if not free or changed:
            w.locks = {n: h for n, h in w.locks.items() if h != "space"}
            raise                                                # it stays, and the COMMIT is owed
        none = len(c) == start and not made                      # nothing was made: that is said too, for the same reason
        if none or (len(c) == end and tag_stands(c, end, tag)) or torn_space(c, sec, tag):
            try:                                                 # nobody wrote behind it or into it: give it back
                if "give-back-untold" not in MUT:
                    p_unit(w, lg, ("V",))
                try:
                    if not none:
                        p_len(w, uid, start, sec.tid)
                except Refused:
                    if not torn_space(c, sec, tag):
                        p_unit(w, lg, ("X",))                    # it is still there
                    raise
                if "give-back-not-synced" not in MUT:
                    s_data(w, uid, lg, "data (given back)")          # before anybody else writes where our bytes stood
                if "give-back-not-durable" not in MUT:
                    p_unit(w, lg, ("v",))
                    s_log(w, lg, "log (given back)")             # what stands at these places from now on is not ours, whatever it looks like
            except Refused:
                pass
            finally:
                w.locks = {n: h for n, h in w.locks.items() if h != "space"}
        w.locks = {n: h for n, h in w.locks.items() if h != "space"}
        raise


def lg_path(w, lg):
    return next(p for p, u in w.names.items() if u == lg)


def at_once(sec):
    """A section that made, replaced or removed a file is brought to the medium by its own COMMIT."""
    return sec.D or sec.N or sec.T is not None


def finish(w, who, path, uid, lg, first=False, alone=True, tid=None):
    """The last section into its file, then Y. One that made, replaced or removed a file is brought to the medium at once (K).
    tid: the transaction whose section it must be."""
    sec = read_log(w, lg).last
    if tid is not None and (sec is None or sec.tid != tid):
        raise Refused()
    st = "ok"
    if uid is not None and w.ino[uid][0] == "d":
        w.lock(app(uid), who)
        try:
            st = apply_plain(w, who, path, uid, lg, first)
        finally:
            w.unlock(app(uid), who)
    if st == "left":
        w.flags |= {"told:" + sec.tid}
    if sec.T is not None and "replaced-untold" not in MUT and (nu := w.names.get(out_note(path, sec.tid))) is not None and not replaced(w, nu):
        p_unit(w, nu, ("R",))                                    # under the log's lock, where every reader asks
    if "no-Y" not in MUT:
        p_unit(w, lg, ("Y",))
    if alone and at_once(sec):
        checkpoint(w, who, path, uid, lg)


# ----------------------------------------------------------------------------------------------------------------------
# After a power failure: what the sections since the last K make of the file, compared with what the medium kept
# ----------------------------------------------------------------------------------------------------------------------
def power_redo(w, who, path, uid, lg):
    """Every byte the sections since the last K put into the file has its place, so the redo compares place by place and writes what is not
    there; it can be done again from its start after any death. Only where a program that came first after the failure has written into
    a place of ours, the records from there on get a new place, and that is a section of its own (R), written down before it is done."""
    log = read_log(w, lg)
    last = log.last
    if last.D or (last.T is not None and (not is_cut(w.cells(uid), last) or (last.S is None and last.list()))):
        finish(w, who, path, uid, lg)                            # these are the last of their log and look at the file itself
        return
    w.lock(app(uid), who)
    try:
        cut_unfinished(w, who, uid, lg, damaged_is_refused=False)   # a part of ours is in the log whole
        c = w.cells(uid)
        pieces, values, tags, ends, back, owed = [], {}, {ZERO}, set(), None, set()
        for s in log.secs if "redo-the-last-only" not in MUT else log.secs[-1:]:
            if s.U:
                continue
            if s.T is not None:
                pieces, values = [], {}
            if s.O is not None:
                at = s.O[0]
                for r in split(s.O[1]):
                    pieces.append((at, r))
                    at += len(r)
            if s.S is not None:
                tags.add(tag_of(body_of(s), s.S)[0])
                ends.add(s.S[0] + s.S[2] - 1)
                at = s.S[0]
                back = len(pieces) if s.v else None
                owed |= {len(pieces)} if s.S[1] else set()
                for r in ((s.S[1],) if s.S[1] else ()) + s.list():
                    pieces.append((at, r))
                    at += len(r)
            for off, before, after in s.W:
                values.setdefault(off, []).extend((before, after))
        places = [(at, values.pop(at, [r]), r) for at, r in pieces]
        want = [(at, v[-1], v + [r]) for at, v, r in places]

        def ours(at, vs, blank=True):
            have = w.cells(uid)[at:at + len(vs[0])]
            return all((blank and b in tags) or any(v[i] == b for v in vs) for i, b in enumerate(have))
        inside = [i for i, (at, _, _) in enumerate(want) if at < len(c)]
        unfit = [i for i in inside if (back is not None and i >= back) or not ours(want[i][0], want[i][2])]
        moved = len(want)
        def proof(i):                                            # a byte that only the completing of a place can have written
            if KIND == "var" and c[i][0] == "[" and "length-proves" not in MUT:
                return False                                     # the length word of a record is the same in many records
            return c[i] not in tags and not (i in ends and i and c[i - 1] in tags - {ZERO})
        seen = [i for i in inside if i not in unfit and any(proof(j) for j in range(want[i][0], min(len(c), want[i][0] + len(want[i][1]))))]
        first = next((i for i in unfit if not any(j > i for j in seen)), None)
        if first is not None and "never-move" not in MUT:
            moved = first                                        # no byte of ours stands behind it (zeros and the tag with its last byte prove nothing): it was appended there, not rewritten
            keep = max(i + 1 for i in range(len(c)) if proof(i))
            if "cut-inside" not in MUT:                          # never inside a record: another's may end in zeros
                edge = want[first][0]
                while edge < keep:
                    edge = {"line": keep, "var": max(edge + 1, frame(c, edge)), "fixed": edge + 2}[KIND]
                keep = edge
            if back is None and keep < len(c) <= want[-1][0] + len(want[-1][1]):
                p_len(w, uid, keep, "R")                         # what is left of the space behind it: zeros and the tag
        if back is not None:
            moved = min(moved, back)                             # given back: nothing of these is there
        fixes = [(at, r) for i, (at, r, _) in enumerate(want) if i < moved and i not in unfit]
        if moved == len(want) and fixes and fixes[-1][0] + len(fixes[-1][1]) > len(c) and "redo-unreserved" not in MUT:
            at, r = fixes[-1]
            p_write(w, uid, at + len(r) - 1, r[-1:], "R", "R")   # the last byte first: whoever appends now comes behind our places
        versions = {at: vs for at, _, vs in want}
        for at, r in fixes:
            if ours(at, versions[at]) or "redo-unlocked" in MUT:
                fix(w, uid, at, r, who)
        for off, vs in sorted(values.items()):
            if len(w.cells(uid)) >= off + len(vs[-1]) and (ours(off, vs, "zeros-everywhere" in MUT) or "redo-over-a-later-change" in MUT):
                fix(w, uid, off, vs[-1], who)                    # else neither before nor after of any section: changed since by somebody else
        tail = tuple([r for i, (_, r, _) in enumerate(want) if i >= moved and i not in owed])   # the line end an open line was owed is measured anew
        if tail:
            cut_unfinished(w, who, uid, lg)
            if "redo-on-the-cache" not in MUT:
                s_data(w, uid, lg, "data (redone)")
            parts = tuple(dict.fromkeys([p for x in log.secs for p in x.parts]))
            p_unit(w, lg, ("SEC", "R", w.boot, None, False, None, tail, (), (len(w.cells(uid)), ()), measure(w, uid, tail, log.count + 1), "", parts))
            s_log(w, lg, "log (R)")
            apply_plain(w, who, path, uid, lg, True)
            p_unit(w, lg, ("Y",))
    finally:
        w.unlock(app(uid), who)


def split(cells):
    """Cells of other programs in pieces that can be compared: records, or lines."""
    out, cur = [], ()
    for i, c in enumerate(cells):
        cur += (c,)
        if c == NL if KIND == "line" else frame(cur, 0) == len(cur) if KIND == "var" else len(cur) == 2:
            out.append(cur)
            cur = ()
    return tuple(out + [cur] if cur else out)


def fix(w, uid, at, r, who):
    """The look (the caller's, just before, no operation between) and the writes are one step for whoever rewrites: the record is held."""
    have, lock = w.cells(uid)[at:at + len(r)], f"rec:{uid}:{at // 2}"
    if have != r and "redo-unlocked" not in MUT:
        w.lock(lock, who, bounded=True)
    for i, b in enumerate(r):
        if have[i:i + 1] != (b,):
            p_write(w, uid, at + i, (b,), "R")
    w.unlock(lock, who)
    if uid in w.exc:                                             # the oracle: these cells are a record of ours now
        w.exc[uid] = tuple(i for i in w.exc[uid] if not at <= i < at + len(r))
    excuse(w, uid, at, r)


def excuse(w, uid, at, r):
    """The oracle: what the power left of another's line moves with the others, zeros and all."""
    if KIND == "line" and ZERO in r:
        w.exc[uid] = tuple(sorted(set(w.exc.get(uid, ())) | {at + i for i, b in enumerate(r) if b == ZERO}))


def cut_torn_end(w, lg):
    units = w.ino[lg][5]
    if len(whole(units)) < len(units):
        p_cutlog(w, lg, len(whole(units)))


def catch_up(w, who, path, lg, uid=None, decider=None):
    """Finish what a dead run unit or a power failure left undone in this log. The log's lock is held, and every COMMIT holds it from
    its section to its Y: a section with no Y found here has no living owner. Before anything is added to the log, and by every OPEN.
    uid: the file the caller has open, when it is not to be the one at the path. decider: the log of another file, whose lock the caller
    holds too: what it says is on the medium."""
    cut_torn_end(w, lg)
    log = read_log(w, lg)
    uid = w.names.get(path) if uid is None else uid
    if log.last is None:
        return "00"
    sec = log.last
    if sec.Y and sec.boot == w.boot:
        if sec.tid == "R":
            checkpoint(w, who, path, uid, lg)
        return "00"
    if "act-on-the-cache" not in MUT:
        s_log(w, lg, "log (as found)")
    if sec.co and not sec.C and not sec.U:
        says = "C" if decider is not None and sec.tid in decisions(w, decider) else look(w, sec.co, sec.tid)
        if says is None:
            return "30"
        p_unit(w, lg, (says,))
        sec = read_log(w, lg).last
    if uid is None or (ident(w, uid) != log.ident and "no-identity-check" not in MUT):
        if not settle_parts(w, who, lg):
            return "30"
        if sec.D and not sec.U:
            p_syncdir(w, dirof(path))
        else:
            w.flags |= {"told:" + s.tid for s in read_log(w, lg).secs if not s.U and s.tid != "R"}
        p_unit(w, lg, ("K", 0))                                  # not its file any more
        return "00"
    if sec.boot == w.boot or (w.ino[uid][0] == "d" and "trust-Y" in MUT):
        if sec.U or sec.Y:
            if not sec.Y:
                p_unit(w, lg, ("Y",))
        else:
            finish(w, who, path, uid, lg)
        if sec.tid == "R":
            checkpoint(w, who, path, uid, lg)
        return "00"
    if sec.U and len(log.secs) == 1:
        p_unit(w, lg, ("K", log.base))
        return "00"
    if sec.U:
        p_unit(w, lg, ("Y",))
    if w.ino[uid][0] == "v":
        finish(w, who, path, uid, lg)
    else:
        power_redo(w, who, path, uid, lg)
    if read_log(w, lg).secs:
        checkpoint(w, who, path, uid, lg)
    return "00"


def look(w, co, tid):
    """Whether the first participant's log holds the transaction. Its directory is known by its own identity, so a volume that is not
    mounted (an empty directory in its place) is not taken for a log that is not there.
    No lock is taken. So nothing is written: what stands behind the last whole unit may be a living program's, and it says nothing of this
    transaction, whose run unit is dead: its section is whole, or never will be. An answer is synced before it is given; one whose sync was
    refused before must be written again, and that is for a holder of the lock."""
    if dpath(co) in w.flags:
        return None if "missing-means-undecided" not in MUT else "U"
    for _, lg in logs_in(w, co):
        if tid in decisions(w, lg):
            if "asker-cuts" in MUT:
                cut_torn_end(w, lg)
            if lg not in w.gone:
                p_sync(w, lg, "log (the first participant's, as found)")
            elif f"log:{co}" in w.locks:
                return None
            else:                                                # nobody is at it: whoever asks takes the lock, and never waits for it
                s_log(w, lg, "log (the first participant's, as found)")
            return "C"
    return "U"


def settle_parts(w, who, lg):
    """A first participant's log keeps its decisions until every other participant has its own copy of the answer on the medium."""
    if lg in w.gone and any(s.parts for s in read_log(w, lg).secs):
        s_log(w, lg, "log (the others rest on it)")
    for s in read_log(w, lg).secs:
        for p in s.parts if "coordinator-forgets" not in MUT else ():
            if p in CUR.stores:
                if settle_store(w, who, p) != "00":
                    return False
                if p in w.names:
                    p_sync(w, w.names[p], "store (checkpoint)")
            if dpath(p) in w.flags:
                return False
            mine = f"log:{p}" in w.locks
            w.lock("log:" + p, who)
            for _, o in logs_in(w, p):
                if o == lg:
                    continue
                if catch_up(w, who, p, o, decider=lg) != "00":
                    return False
                s_log(w, o, "log (another participant's)")
            if not mine:
                w.unlock("log:" + p, who)
    return True


def checkpoint(w, who, path, uid, lg):
    """Everything in the log into the medium, then K."""
    if not settle_parts(w, who, lg):
        return False
    last = read_log(w, lg).last
    if uid is not None and not (last and last.D and not last.U):
        mine = w.locks.get(app(uid)) == who
        if w.ino[uid][0] == "d":
            w.lock(app(uid), who)
        try:
            if w.ino[uid][0] == "d":
                cut_unfinished(w, who, uid, lg, damaged_is_refused=False)
            if "K-before-the-sync" not in MUT:
                s_data(w, uid, lg, "data (checkpoint)")
            base = len(w.cells(uid)) if w.ino[uid][0] == "d" else 0
            p_unit(w, lg, ("K", base))
        finally:
            if not mine:
                w.unlock(app(uid), who)
    else:
        p_syncdir(w, dirof(path))
        p_unit(w, lg, ("K", 0))
    return True


# ----------------------------------------------------------------------------------------------------------------------
# The log's life: made by the first COMMIT, removed by the last user's CLOSE or by an OPEN that finds no user
# ----------------------------------------------------------------------------------------------------------------------
def open_log(w, who, path, uid):
    """The log's lock is held; the append byte too, when the file is plain. A new log begins with what the medium holds."""
    lgp = log_path(w, path, uid)
    if lgp not in w.names and uid in w.gone:
        raise Refused()                                          # the base cannot be known to be on the medium any more: no COMMIT on this file
    while lgp not in w.names:
        make_in_dir(w, path, lgp, "u", who)
    if not read_log(w, w.names[lgp]).ident:                      # new, or cut to begin anew
        if w.ino[uid][0] == "d" and "base-not-synced" not in MUT:
            p_sync(w, uid, "data (base)")
        p_unit(w, w.names[lgp], ("G", ident(w, uid), len(w.cells(uid)) if w.ino[uid][0] == "d" else 0))
    w.locks[f"user:{lgp}|{who}"] = who
    return w.names[lgp]


def make_in_dir(w, path, name, typ, who):
    """Make a file in the lock directory. Another program's entry step may take the empty directory away in between: once more."""
    while True:
        if dpath(path) not in w.names:
            p_create(w, dpath(path), "D", who)
        try:
            return p_create(w, name, typ, who)
        except Missing:
            pass


def persist_names(w, path, lgp):
    """The log decides nothing before its name and its directory's name are durable."""
    if "log-name-not-synced" in MUT:
        return
    if not w.durable_name(lgp):
        p_syncdir(w, dpath(path))
    if not w.durable_name(dpath(path)):
        p_syncdir(w, ".")


def users(w, lgp):
    return any(n.startswith(f"user:{lgp}|") for n in w.locks)


def begin_anew(w, who, path, uid, lg):
    """The log is long: everything into the medium, K (no sync: a log that comes back repeats what the medium has), the notes it answers gone for good, and then it is empty: open_log writes G."""
    if not checkpoint(w, who, path, uid, lg):
        return
    if "note-removal-not-synced" not in MUT and any(u[0] == "SEC" and u[5] for u in w.ino[lg][5]):
        for p in [p for p in w.listdir(dpath(path)) if "/made-" in p and "new:" + p not in w.locks]:
            p_remove(w, p)
        p_syncdir(w, dpath(path))
    p_cutlog(w, lg, 0)


def let_go(w, who, path, lgp):
    """The log's lock is held, everything in it is applied, and nobody else uses it: bring it to the medium and remove it."""
    lg = w.names[lgp]
    log = read_log(w, lg)
    if log.secs:
        if not checkpoint(w, who, path, w.names.get(path), lg):
            return
    if log.count and "removed-untold" not in MUT:
        s_log(w, lg, "log (K)")
    p_remove(w, lgp)


def entry(w, who, path):
    """An OPEN or a DELETE FILE by this name: '00', or '30' when a transaction cannot be finished or undone from here."""
    d = dpath(path)
    if d not in w.names or d in w.flags:
        return "00"
    st = "00"
    w.lock("log:" + path, who)
    try:
        logs, uid = logs_in(w, path), w.names.get(path)
        for lgp, lg in logs:
            if st == "00" and (not users(w, lgp) or (uid is not None and ident(w, uid) == read_log(w, lg).ident)):
                st = catch_up(w, who, path, lg)                  # a log of another file with a living user is that user's to finish
        if st == "00":
            decided = [t for _, lg in logs for t in decisions(w, lg)]
            notes = False
            for p in w.listdir(d):
                if "/log-" in p or "new:" + p in w.locks:
                    continue
                if "/made-" in p:
                    notes = True
                    if p.rsplit("-", 1)[1] not in decided or "note-alone" in MUT:
                        remove_created(w, who, path, w.ino[w.names[p]][5])
                p_remove(w, p)
            if (notes or any(u[0] == "SEC" and u[5] for _, lg in logs for u in w.ino[lg][5])) and logs and "note-removal-not-synced" not in MUT:
                p_syncdir(w, d)                                  # the note does not come back without the log that answers it
            for lgp, lg in logs:
                if not users(w, lgp):
                    let_go(w, who, path, lgp)
            if d in w.names and not w.listdir(d):
                p_remove(w, d)
    except Refused:
        st = "30"
    w.unlock("log:" + path, who)
    return st


def decisions(w, lg):
    """The transactions this log holds as committed, those before the last K too."""
    out = []
    for u in whole(w.ino[lg][5]):
        if u[0] == "SEC":
            out.append(u[1])
        elif u[0] == "U":
            out.pop()
    return out


def remove_created(w, who, path, units):
    """The empty file an undecided transaction created goes, if it is that file, still empty, and nobody else has it open."""
    uid = w.names.get(path)
    if uid is None or not units or (ident(w, uid) != units[0][1] and "no-identity-check" not in MUT):
        return
    if w.cells(uid) and "remove-nonempty" not in MUT:
        return
    if "remove-while-open" not in MUT:
        if any(u == uid and h != who for h, u in w.hnd) or w.locks.get(f"excl:{uid}", who) != who:
            return
        w.locks[f"excl:{uid}"] = who                             # as a DELETE FILE asks for it: whoever opens now is refused or waits
    p_remove(w, path, units[0][2], only=uid)
    p_syncdir(w, dirof(path))
    w.unlock(f"excl:{uid}", who)


# ----------------------------------------------------------------------------------------------------------------------
# COMMIT and ROLLBACK
# ----------------------------------------------------------------------------------------------------------------------
def release(w, who):
    w.locks = {n: h for n, h in w.locks.items() if h != who or not n.startswith(("rec:", "excl:", "append:", "log:", "own:", "new:"))}


def section_of(w, tid, uid, lg, changes, co, parts):
    """Write the section of one file. The log's lock and the append byte are held."""
    log = read_log(w, lg)
    a, wr, t, d, new = (), {}, None, False, None
    for x in changes:
        if x[0] in "TD":
            a, wr, t, d = (), {}, x[1] if x[0] == "T" else None, x[0] == "D"
        elif x[0] == "A":
            a += (x[1],)
        elif x[0] == "W" and replaced(w, x[4]) and "old-rewrites-kept" not in MUT:
            continue                                             # made in content that somebody's COMMIT has replaced: it goes with that content
        elif x[0] == "W":
            wr[x[1]] = (wr[x[1]][0] if x[1] in wr else x[2], x[3])
        else:
            new = x[1]
    s = o = None
    if t is not None and w.ino[uid][0] == "d":
        t = min(t, len(w.cells(uid)))                            # shorter: another tool cut it
        others, t = w.cells(uid)[t:], len(w.cells(uid)) if t else None
        if t is not None:                                        # what others appended since the OPEN OUTPUT stays, before ours
            a = split(others) + a
            s = (0, (), sum(map(len, a)), log.count + 1) if a else None
    if w.ino[uid][0] == "d" and t is None and not d:             # also when there was no old content: the list is appended
        c, known = w.cells(uid), log.known()
        if len(c) > known and "others-not-logged" not in MUT:
            o = (known, c[known:])                               # what others appended since the last section: the log has every byte, no hole can stay
        if a:
            s = measure(w, uid, a, log.count + 1)
    if CUR.in_parts:
        n = len(w.ino[lg][5])
        p_unit(w, lg, ("PART", tid))
        tick(w, "write log SEC")
        w.op(lg, ("a", n + 1, ("SEC", tid, w.boot, t, d, new, a, tuple([(k, *v) for k, v in sorted(wr.items())]), o, s, co, parts)))   # where it belongs, whatever became of the log
        return
    p_unit(w, lg, ("SEC", tid, w.boot, t, d, new, a, tuple([(k, *v) for k, v in sorted(wr.items())]), o, s, co, parts))


def stale(w, uid, lg):
    """Whether somebody cut the file, or wrote it anew, since the log's last section: what it holds is not to be done again."""
    log, c = read_log(w, lg), w.cells(uid)
    sec = next((s for s in reversed(log.secs) if s.S and not s.U), None)
    if len(c) < log.known():
        return True
    if sec is None:
        return False
    end = sec.S[0] + sec.S[2]
    return c[end - 1] != body_of(sec)[-1]


def store_after(v):
    """A store's content after the COMMIT of the transaction open in it. An OPEN OUTPUT is part of that transaction: the records that were
    there at the OPEN OUTPUT go, those that others wrote since stay."""
    _, _, adds, _, base = v[3]
    if "store-cut-others" in MUT and base:
        return adds
    return tuple((Counter(v[2]) - Counter(base)).elements()) + adds


def commit(w, who, tid, files, stores, dies=False):
    """files: (path, uid, changes) each, in the order of the locks, stores: (path, uid) each with an in-file transaction. '00'; '30': not committed,
    rolled back; 'owed': committed, not yet in every file; 'unknown': the medium has not said whether it is committed. dies: right after the decision."""
    if not files and len(stores) == 1:                           # one keyed file: the store's own COMMIT, as it is today
        uid = stores[0][1]
        w.tx[tid] = "maybe"
        p_val(w, uid, lambda v: ("S", v[1], store_after(v), None))
        p_sync(w, uid, "store (commit)")
        w.tx[tid] = "yes"
        release(w, who)
        return "00"
    parts = [f[0] for f in files] + [s[0] for s in stores]
    if not files:
        files = ((stores[0][0], stores[0][1], ()),)              # the decision stands in the log of the first keyed file
    co, logs, cut = files[0][0], {}, {}
    parts = tuple(p for p in parts if p != co or (stores and stores[0][0] == co))
    try:
        for path, _, _ in files:
            w.lock("log:" + path, who)
        for path, uid, _ in files:
            lgp = log_path(w, path, uid)
            if lgp in w.names and catch_up(w, who, path, w.names[lgp], uid) != "00":
                raise Refused()
        for path, uid, _ in files:
            lg = w.names.get(log_path(w, path, uid))
            if CUR.short_log and lg is not None and read_log(w, lg).count:
                begin_anew(w, who, path, uid, lg)                # before any append byte is taken: it may need the other files' logs
        for path, uid, _ in files:
            if w.ino[uid][0] == "d":
                w.lock(app(uid), who)
            if w.ino[uid][0] == "d" and not (lgs := w.names.get(log_path(w, path, uid))) or w.ino[uid][0] == "d" and not read_log(w, lgs).ident:
                cut_unfinished(w, who, uid, lgs)
            logs[path] = open_log(w, who, path, uid)
            if w.ino[uid][0] == "d":
                cut_unfinished(w, who, uid, logs[path])
            if w.ino[uid][0] == "d" and "cut-unnoticed" not in MUT and stale(w, uid, logs[path]):
                w.unlock(app(uid), who)
                checkpoint(w, who, path, uid, logs[path])
                w.lock(app(uid), who)
        for path, uid, changes in files:
            if CUR.shared and any(x[0] == "W" for x in changes) and "before-not-synced" not in MUT:
                s_data(w, uid, logs[path], "data (others may have written)")   # the images before may be what others wrote: they must be on the medium
            if any(x[0] == "N" for x in changes) and "created-name-not-synced" not in MUT:
                p_syncdir(w, dirof(path))
            persist_names(w, path, log_path(w, path, uid))
        for path, uid, changes in files[1:]:
            section_of(w, tid, uid, logs[path], changes, co, ())
            if "prepare-not-synced" not in MUT:
                s_log(w, logs[path], "log (prepared)")
        for path, uid in stores:
            p_val(w, uid, lambda v: ("S", v[1], v[2], ("prepared", tid, v[3][2], co, v[3][4])))
            if "prepare-not-synced" not in MUT:
                p_sync(w, uid, "store (prepared)")
        path, uid, changes = files[0]
        cut[path] = len(w.ino[logs[path]][5])
        w.tx[tid] = "maybe"
        section_of(w, tid, uid, logs[path], changes, "", parts)
        if "decision-not-synced" not in MUT:
            s_log(w, logs[path], "log (the decision)")
        w.tx[tid] = "yes"
        if dies:
            raise Died()
    except Refused:
        try:                                                     # take back what was to decide, and have that acknowledged
            if w.tx[tid] == "maybe" and "refused-sync-ignored" not in MUT:
                p_cutlog(w, logs[co], cut[co])
                s_log(w, logs[co], "log (taken back)")
            for path, _, _ in files[1:]:
                if path in logs and (last := read_log(w, logs[path]).last) and last.tid == tid:
                    p_unit(w, logs[path], ("U",))
                    p_unit(w, logs[path], ("Y",))
        except Refused:
            return "unknown"
        rollback(w, who, tid, files, stores)
        return "30"
    st = "00"
    for path, uid, changes in files:
        if not changes:
            p_unit(w, logs[path], ("Y",))
            continue
        try:
            if path != co:
                p_unit(w, logs[path], ("C",))
            finish(w, who, path, uid, logs[path], first=True, alone=False, tid=tid)
        except Refused:
            st = "owed"
    for path, uid in stores:
        try:
            p_val(w, uid, lambda v: ("S", v[1], store_after(v), None))   # synced by the first participant's checkpoint
        except Refused:
            st = "owed"
    if st == "00":                                               # every participant has it: only now may a log forget
        try:
            for path, uid, _ in files:
                if any(at_once(s) for s in read_log(w, logs[path]).secs):
                    checkpoint(w, who, path, uid, logs[path])
            remove_made(w, who, files, True)
        except Refused:
            pass                                                 # nothing is lost by a checkpoint that comes later
        release(w, who)
    else:
        w.locks = {n: h for n, h in w.locks.items() if h != who or not n.startswith(("append:", "log:"))}
    return st


def remove_made(w, who, files, committed):
    """new-<tid> goes with the COMMIT. The note of a creation stays until the log that answers it goes (the entry step removes the notes
    for good first): one that came back alone after a power failure would take an empty file for undecided."""
    for path, _, _ in files:
        for p in [p for p in w.names if p.startswith(dpath(path) + "/") and w.locks.get("new:" + p) == who]:
            try:
                if not committed or "/made-" not in p:
                    p_remove(w, p)
            except Refused:
                pass
            w.unlock("new:" + p, who)


def rollback(w, who, tid, files, stores):
    w.tx[tid] = "none"
    for path, uid, changes in files:
        note_ = next((p for p in w.names if p.startswith(dpath(path) + "/made-") and w.locks.get("new:" + p) == who), None)
        if note_:
            try:
                remove_created(w, who, path, w.ino[w.names[note_]][5])
            except Refused:
                pass
    for path, uid in stores:
        try:
            p_val(w, uid, lambda v: ("S", v[1], v[2], None))
        except Refused:
            pass
    remove_made(w, who, files, False)
    release(w, who)


# ----------------------------------------------------------------------------------------------------------------------
# A keyed file says itself what is open in it, by whatever name it is reached
# ----------------------------------------------------------------------------------------------------------------------
def alive(w, tid, who):
    return any(h == tid[0].upper() and h != who and n.startswith(("own:", "user:", "excl:")) for n, h in w.locks.items())


def settle_store(w, who, path):
    uid = w.names.get(path)
    if uid is None:
        return "00"
    v = w.cells(uid)
    mark = v[3]
    if mark is None or alive(w, mark[1], who):
        return "00"                                              # nothing open, or its owner lives and its locks govern
    if mark[0] == "open":
        p_val(w, uid, lambda v: ("S", v[1], v[2], None) if v[3] == mark else v)
        return "00"
    says = look(w, mark[3], mark[1])
    if says is None:
        return "30"
    p_val(w, uid, lambda v: ("S", v[1], store_after(v) if says == "C" else v[2], None) if v[3] == mark else v)
    return "00"


def open_store(w, who, path):
    st = entry(w, who, path)
    return st if st != "00" else settle_store(w, who, path)


# ----------------------------------------------------------------------------------------------------------------------
# The statements of a transaction. A's state: (next statement, transaction number, ((path, uid, changes), ...), ((path, uid), ...))
# ----------------------------------------------------------------------------------------------------------------------
def note(w, tid, what):
    w.ch[tid] = {**w.ch[tid], "do": w.ch[tid]["do"] + (what,)}


def start_tx(w, tid):
    if tid not in w.tx:
        w.tx[tid] = "open"
        w.ch[tid] = {"home": frozenset(), "do": ()}


def begin_on(w, tid, path, uid, files):
    """The file is part of the transaction from its first change on. Nothing is written anywhere before the COMMIT."""
    if any(f[0] == path for f in files):
        return files
    w.ch[tid] = {**w.ch[tid], "home": w.ch[tid]["home"] | {uid}}
    return tuple(sorted(files + ((path, uid, ()),), key=lambda f: CUR.paths.index(CUR.links.get(f[0], f[0]))))


def add(files, path, change):
    return tuple([(p, u, c + (change,)) if p == path else (p, u, c) for p, u, c in files])


def exclusive(w, uid, who):
    if any(u == uid and h != who for h, u in w.hnd):
        raise Blocked()
    w.lock(f"excl:{uid}", who, bounded=True)


def change(w, who, tid, k, arg, files, alias=None):
    """One changing statement on a plain file, by the name arg[0]; alias: the name the oracle knows the file by."""
    path = arg[0]
    known = alias or path
    other = next((w.names[p] for p in w.listdir(dpath(path)) if "/out-" in p and w.locks.get("new:" + p, who) != who), None) if dpath(path) in w.names else None
    uid = next((u for p, u, _ in files if p == path), w.names.get(path))
    if uid is None:
        raise Refused()                                          # the OPEN finds no file
    files = begin_on(w, tid, path, uid, files)
    if k == "W":
        note(w, tid, ("A", known, arg[1]))
        return add(files, path, ("A", rec(arg[1])))
    if k == "RW":
        slot, token = arg[1:]
        w.lock(f"rec:{uid}:{slot}", who, bounded=True)
        have = w.cells(uid)[slot_off(slot):slot_off(slot) + 2]
        if len(have) < 2:
            raise Blocked()
        note(w, tid, ("W", known, slot, token, have, f"cut:{uid}" in w.flags))
        w.rew += ((uid, slot, tid, token, 0),)
        return add(files, path, ("W", slot_off(slot), have, rec(token), other))
    exclusive(w, uid, who)                                       # nobody else has it open at this moment; DELETE FILE: until the COMMIT
    if k == "OO":
        make_in_dir(w, path, out_note(path, tid), "u", who)
        w.locks["new:" + out_note(path, tid)] = who
        w.unlock(f"excl:{uid}", who)                             # from here on the sharing mode says who may open it
        note(w, tid, ("T", known, tuple([o[2] for o in w.out.get(uid, ())])))
        return add(files, path, ("T", len(w.cells(uid))))
    note(w, tid, ("D", known))
    return add(files, path, ("D",))


def statement(w, who="A"):
    i, n, files, stores = w.A
    k, *arg = CUR.program[i]
    tid = f"a{n}"
    start_tx(w, tid)
    try:
        if k not in ("CM", "RB", "END") and not any(f[0] == arg[0] for f in files + stores):
            if (open_store if arg[0] in CUR.stores else entry)(w, who, arg[0]) != "00":   # the file's OPEN
                raise Refused()
        if k in ("W", "RW", "OO", "DF"):
            files = change(w, who, tid, k, arg, files)
        elif k == "KOO":
            uid = w.names[arg[0]]
            exclusive(w, uid, who)
            note(w, tid, ("T", arg[0], tuple([o[2] for o in w.out.get(uid, ())])))
            for t in arg[1]:
                note(w, tid, ("A", arg[0], t))
            stores = tuple(sorted(stores + ((arg[0], uid),), key=lambda f: CUR.paths.index(f[0])))
            p_val(w, uid, lambda v: ("S", v[1], v[2], ("open", tid, arg[1], None, v[2])))
            w.locks[f"own:{arg[0]}:{who}"] = who
            w.unlock(f"excl:{uid}", who)
        elif k == "NEW":                                         # an OPEN that creates the file, empty, at once
            note(w, tid, ("N", *arg))
            uid = p_create(w, arg[0], "d", who)
            files = begin_on(w, tid, arg[0], uid, files)
            made = f"{dpath(arg[0])}/made-{tid}"
            nu = make_in_dir(w, arg[0], made, "u", who)
            w.locks["new:" + made] = who
            p_unit(w, nu, ("N", ident(w, uid), tid))
            files = add(files, arg[0], ("N", ident(w, uid)))
            w.flags |= {"N-logged"}
        elif k == "KW":
            uid = w.names[arg[0]]
            note(w, tid, ("A", *arg))
            if not any(s[0] == arg[0] for s in stores):
                stores = tuple(sorted(stores + ((arg[0], uid),), key=lambda f: CUR.paths.index(f[0])))
                w.locks[f"own:{arg[0]}:{who}"] = who
            p_val(w, uid, lambda v: ("S", v[1], v[2], ("open", tid, (v[3][2] if v[3] else ()) + (arg[1],), None, v[3][4] if v[3] else ())))
        elif k == "RB":
            rollback(w, who, tid, files, stores)
            files, stores, n = (), (), n + 1
        else:                                                    # CM; END: the end of the run unit, a COMMIT
            if (st := commit(w, who, tid, files, stores) if files or stores else "00") == "unknown":
                w.kill(who)
                return
            if st == "owed":                                     # each later statement tries again; here once, by the entry step's own routine
                try:
                    for path, _, _ in files:
                        w.lock("log:" + path, who)
                    for path, uid, _ in files:
                        catch_up(w, who, path, w.names[log_path(w, path, uid)], uid)
                        if tid not in decisions(w, w.names[log_path(w, path, uid)]):
                            raise Violation(f"I3: the log does not have the decided transaction {tid} any more that is to be carried out")
                    for path, _ in stores:
                        w.locks = {l: h for l, h in w.locks.items() if not l.startswith(("own:", "user:"))}
                        settle_store(w, who, path)
                except Refused:
                    w.kill(who)
                    return
                release(w, who)
            files, stores, n = (), (), n + 1
            if k == "END":
                end_of(w, who)
                return
    except Refused:                                              # refused in the middle: item 8's ROLLBACK, and the run unit's end
        if w.tx.get(tid) == "open":
            rollback(w, who, tid, files, stores)
        w.kill(who)
        return
    w.A = (i + 1, n, files, stores)
    if i + 1 == len(CUR.program):
        w.kill(who)


def end_of(w, who):
    """The CLOSE of its files: the last user of a log brings it to the medium and removes it."""
    for n in [n for n, h in w.locks.items() if h == who and n.startswith("user:")]:
        w.unlock(n, who)
        entry(w, who, dirof(n[5:])[2:])
    w.kill(who)


# ----------------------------------------------------------------------------------------------------------------------
# The other actors' events. Each is one step for the others: it runs whole, or not (Blocked) while a lock keeps it out
# ----------------------------------------------------------------------------------------------------------------------
def reach(w, where):
    """The file an outside program works on: by the handle it has open (under the first name), or by a name."""
    uid = next((u for h, u in w.hnd if h == "O"), None) if where == "handle" else w.names.get(where)
    if uid is None or f"excl:{uid}" in w.locks:
        raise Blocked()
    return uid


def ev_append(where, token):
    def run(w):
        uid = reach(w, where)
        w.lock(app(uid), "O")
        c, r = w.cells(uid), rec(token)
        if lead_for(c) and where != "G" and "open-line-unasked" not in MUT and (lg := w.names.get(log_path(w, "F", uid))) is not None:
            w.unlock(app(uid), "O")                              # a last record that is not whole may be a space: finish what stands, look again
            w.lock("log:F", "O")
            if catch_up(w, "O", "F", lg, uid) != "00":
                raise Blocked()
            w.unlock("log:F", "O")
            w.lock(app(uid), "O")
            c = w.cells(uid)
        lead = lead_for(c)
        if KIND == "var" and not ends_whole(c):
            at = whole_end(c)
            if c[at][0] != "[":
                raise Blocked()                                  # no head of a record: damage, or a space; the WRITE is refused ('30')
            w.op(uid, ("l", at))                                 # an unfinished record: cut off, and that is durable before the next one is written
            w.flush(uid)
            c = w.cells(uid)
        if where == "G" and KIND == "line" and c and c[-1][0] == "#":
            w.flags |= {f"ended:{w.nuid}"}                       # LIMITS: another name ends the space of a one-byte list
        if lead == (NL,) and any((NL,) in s.list() for p, u in w.names.items() if "/log-" in p for s in read_log(w, u).secs if s.boot != w.boot):
            w.flags |= {f"equal::{w.nuid}"}                      # the same limit: its line end is taken for our empty line
        if any(any(len(q) == len(r) and all(a in (b, ZERO) for a, b in zip(r, q)) for q in s.list()) for p, u in w.names.items() if "/log-" in p for s in read_log(w, u).secs if (s.boot != w.boot or not s.Y) and (not s.v or ("v",) not in w.ino[u][3] or uid in w.gone)):
            w.flags |= {f"equal:{token}:{w.nuid}"}                        # the known limit: see LIMITS
        if r == (NL,) and any(s.S and s.boot != w.boot and (sum(s.list(), ()) + (ZERO,) * len(c))[max(len(c) + len(lead) - s.S[0], 0)] == NL
                              for p, u in w.names.items() if "/log-" in p for s in read_log(w, u).secs):
            w.flags |= {f"equal::{w.nuid}"}                      # the same limit: an empty line where a line of ours ends
        if KIND == "line" and not CUR.strict and not CUR.mixed and w.A is None:   # LIMITS: a line over a space whose giving back never reached the medium
            w.flags |= {f"mixed:{s.S[0]}" for p, u in w.names.items() if "/log-" in p for s in read_log(w, u).secs
                        if s.V and s.boot == w.boot and ("v",) not in w.ino[u][3] and s.S and s.S[0] <= len(c) < s.S[0] + s.S[2]}
        w.exc[uid] = tuple(i for i in w.exc.get(uid, ()) if i < len(c))
        w.op(uid, ("w", len(c), lead + r, "O"))
        w.nuid += 1
        w.out[uid] = w.out.get(uid, ()) + ((token, len(c) + len(lead), w.nuid),)
        if lead and c[-1] == ZERO:                               # it ended a line of cells the power failure lost: no record of its own
            w.exc[uid] = w.exc.get(uid, ()) + (len(c),)
        w.unlock(app(uid), "O")
    return run


def ev_tear(where, token, cells):
    """A program is killed in its WRITE: a part of its record is in the file, and nobody was told of it."""
    def run(w):
        uid = reach(w, where)
        w.lock(app(uid), "O")
        c = w.cells(uid)
        if not ends_whole(c) and c[whole_end(c)][0] == "[":
            w.op(uid, ("l", whole_end(c)))
            w.flush(uid)
        elif not ends_whole(c):
            raise Blocked()
        w.op(uid, ("w", len(w.cells(uid)), rec(token)[:cells], "O"))
        w.nuid += 1
        w.unlock(app(uid), "O")
    return run


def ev_open(path):
    """A program outside the transaction opens the file by its name (its entry step first) and keeps it open."""
    def run(w):
        if w.hnd or entry(w, "O", path) != "00":
            raise Blocked()
        w.hnd += (("O", reach(w, path)),)
        w.pos = ((), next((w.names[p] for p in w.listdir(dpath(path)) if "/out-" in p), None) if dpath(path) in w.names else None)
        w.flags |= {"handle"}
    return run


def asks(w, uid):
    """What each READ and REWRITE of a file opened beside an OPEN OUTPUT begins with, and the log's lock stays until its end."""
    w.lock("log:F", "O")
    lg = w.names.get(log_path(w, "F", uid))
    if lg is not None and catch_up(w, "O", "F", lg, uid) != "00":
        raise Blocked()


def ev_read(slot):
    """The program that opened the file beside the OPEN OUTPUT reads a record."""
    def run(w):
        if w.pos is None or w.pos[0]:
            raise Blocked()
        uid = reach(w, H)
        asks(w, uid)
        have = w.cells(uid)[slot_off(slot):slot_off(slot) + 2]
        if len(have) < 2:
            raise Blocked()
        if any(b == ZERO or b[0] == "#" for b in have):
            raise Violation(f"I2: a program that has the file open reads {show(have)}")
        w.unlock("log:F", "O")
        w.pos = ((slot, have, f"cut:{uid}" in w.flags), w.pos[1])
    return run


def ev_rewrite_read(token):
    """It rewrites the record it has read; the record may be gone with the old content by now: then the REWRITE is, too."""
    def run(w):
        if w.pos is None or not w.pos[0]:
            raise Blocked()
        uid, (slot, old, after_cut) = reach(w, H), w.pos[0]
        if "replaced-unasked" in MUT:
            w.lock("log:F", "O")
        else:
            asks(w, uid)
        gone = replaced(w, w.pos[1]) and not after_cut and "replaced-unasked" not in MUT
        if gone != (f"cut:{uid}" in w.flags and not after_cut):
            raise Violation(f"I2: a REWRITE of the record {show(old)} of the replaced content goes into the new one" if not gone else "I2: a REWRITE is dropped and nothing was replaced")
        if not gone:
            w.nuid += 1
            w.rew += ((uid, slot, old, token, (w.nuid, after_cut)),)
            w.op(uid, ("w", slot_off(slot), rec(token), "RW"))
        w.unlock("log:F", "O")
        w.pos = ((), w.pos[1])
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
    """A REWRITE by a program outside the transaction: it meets the record lock while the owner lives. Under the name of the log it asks,
    with the record held, whether a COMMIT was left unfinished there, and finishes it first."""
    def run(w):
        uid = reach(w, where)
        off = slot_off(slot)
        w.lock(f"rec:{uid}:{slot}", "O", bounded=True)
        w.unlock(f"rec:{uid}:{slot}", "O")
        lg = w.names.get(log_path(w, "F", uid))
        if where == "handle" and lg is not None and "rewrite-does-not-ask" not in MUT:
            w.lock("log:F", "O")
            if catch_up(w, "O", "F", lg, uid) != "00":
                raise Blocked()
            w.unlock("log:F", "O")
        have = w.cells(uid)[off:off + 2]
        for s in [s for p, u in w.names.items() if "/log-" in p for s in read_log(w, u).secs[-1:] if s.S and not s.Y and not CUR.strict]:
            c, end = w.cells(uid), s.S[0] + s.S[2]               # LIMITS: a part of the record that was completed last is set to zeros
            if s.S[0] <= off < end and ZERO in rec(token) and all(b == ZERO or b[0] == "#" for b in c[off + 2:end - 1]):
                raise Blocked()
        olds = [v for p, u in w.names.items() if "/log-" in p for s in read_log(w, u).secs for o, *v in s.W if o == off]
        if len(have) < 2 or have == rec(token) or any(b == ZERO or b[0] == "#" for b in have):
            raise Blocked()
        w.nuid += 1
        w.rew += ((uid, slot, have, token, (w.nuid, f"cut:{uid}" in w.flags)) + (("?",) if any(rec(token) in v for v in olds) and not CUR.strict else ()),)   # LIMITS: set back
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
            if any((s := read_log(w, u).last) and s.V and not s.Y for p, u in w.names.items() if "/log-" in p):
                if not CUR.strict:
                    raise Blocked()                              # LIMITS: a tool cuts inside a space that is being given back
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


def ev_b(path, *changes):
    """A second run unit's whole transaction on the file, by the first name or another. It stays a user of the log until it dies or ends."""
    def run(w):
        nth = sum(1 for t in w.tx if t[0] == "b") + 1
        tid = f"b{nth}"
        if path not in w.names or entry(w, "B", path) != "00":
            raise Blocked()
        reach(w, path)
        start_tx(w, tid)
        files = ()
        for k, *arg in changes:
            files = change(w, "B", tid, k, (path, *arg), files, alias=CUR.links.get(path, path))
        if commit(w, "B", tid, files, ()) != "00":
            raise Blocked()
    return run


def ev_b_decides(*changes):
    """A second run unit's whole transaction over several files, (path, kind, token ...) each. It dies when the COMMIT is decided, before any file has it."""
    def run(w):
        tid = f"b{sum(1 for t in w.tx if t[0] == 'b') + 1}"
        if any(path not in w.names or entry(w, "B", path) != "00" for path, *_ in changes):
            raise Blocked()
        start_tx(w, tid)
        files = ()
        for path, k, *arg in changes:
            reach(w, path)
            files = change(w, "B", tid, k, (path, *arg), files)
        try:
            commit(w, "B", tid, files, (), dies=True)
        except Died:
            w.kill("B")
            return
        raise Blocked()
    return run


def ev_b_output(path):
    """A second run unit's OPEN OUTPUT; ev_b_replaces is its COMMIT."""
    def run(w):
        tid = f"b{sum(1 for t in w.tx if t[0] == 'b') + 1}"
        if w.B is not None or path not in w.names or (w.A is not None and w.A[2]) or entry(w, "B", path) != "00":
            raise Blocked()
        start_tx(w, tid)
        w.B = (tid, change(w, "B", tid, "OO", (path,), ()))
    return run


def ev_b_replaces(path, token):
    def run(w):
        if w.B is None:
            raise Blocked()
        tid, files = w.B
        w.B = None
        if commit(w, "B", tid, change(w, "B", tid, "W", (path, token), files), ()) != "00":
            raise Blocked()
    return run


def ev_b_ends(w):
    if "B" not in w.locks.values():
        raise Blocked()
    end_of(w, "B")


def ev_kill_open(who):
    """A program that has the file open dies."""
    def run(w):
        if not any(h == who for h, _ in w.hnd):
            raise Blocked()
        w.kill(who)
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
        alive = {h for n, h in w.locks.items() if n.startswith("user:")}
        if not alive and not any(n.startswith("new:") for n in w.locks) and "00" == max(sts.values()) and not w.flags & {"power", "refused"} and not any(f.startswith("tool:") for f in w.flags):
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
    """A REWRITE that no sync had confirmed when the power failed may stand or not: the program was never told more."""
    open_ = [r for r in w.rew if len(r) == 6]
    first = None
    for keep in itertools.product((True, False), repeat=len(open_)):
        gone = {r for r, k in zip(open_, keep) if not k}
        try:
            return judge_records(w, path, done, sts, [r[:5] for r in w.rew if r not in gone])
        except Violation as v:
            first = first or v
    raise first


def judge_records(w, path, done, sts, rew):
    rew0 = rew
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
    mixed = [int(f[6:]) for f in w.flags if f.startswith("mixed:")] if "power" in w.flags else []
    toks = tokens_of(cells[:min(mixed)] if mixed else cells, w.exc.get(home, ()), others)
    slots, lists = list(init), {}
    replaced = False                                             # by the last OPEN OUTPUT that was committed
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
    if replaced:                                                 # each REWRITE goes to the record it found, and with that one
        for u, slot, old, new, at in rew:
            if u == home and not isinstance(old, str):
                later += [(old, new)] if at[1] or slot >= len(init) else []
            elif u == home and old in done:
                later += [(x[4], new) for x in acts[old] if x[0] == "W" and x[2] == slot and x[3] == new and (x[5] or slot >= len(init))]
        rew = ()
    for u, slot, old, new, _ in rew:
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
    if mixed:                                                    # LIMITS: what stands in that space is uncertain; what stands before it is not
        if toks[:len(slots)] != slots:
            raise Violation(f"I2: the records that were there changed: {toks}, expected first {slots}")
        return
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
    want = +want
    while "~" in toks:
        i = toks.index("~")
        toks[i:i + 1] = [""] if want[""] > sum(1 for t in toks if t == "") else []
    have = Counter(toks)
    if not CUR.strict and "power" in w.flags:                    # LIMITS: a record of the list rewritten and everything behind it lost
        for t in have - want:
            if any(u == home and not isinstance(o, str) and o == rec(t) for u, _, o, *_ in w.rew):
                want[t] += 1
    for t in have - want:
        n = sum(1 for f in w.flags if f.startswith("lost:" + t + ":"))
        n += sum(1 for u, _, o, new, *_ in rew0 if u == home and new == t and not isinstance(o, str) and any(rec(f.split(":")[1]) == o for f in w.flags if f.startswith("lost:")))
        want[t] += min(n, have[t] - want[t])                     # a record the power took from the file, and the log had kept
        if t == "" and not CUR.strict:
            want[t] += min(have[t] - want[t], sum(1 for f in w.flags if f.startswith("ended:")))
        if t == "Z" and n == 0 and any(f.startswith("lost:") for f in w.flags):
            want[t] = have[t]                                    # what the power left of a record another program lost, moved with the others
    for t in have - want if KIND == "line" and "power" in w.flags and not CUR.strict else ():
        if t.endswith("<") and t[:-1] in want:                   # LIMITS: a torn line that another program ended
            have[t] = 0
    have = +have
    toks = [t for t in toks if have[t]]
    for t in want - have if not CUR.strict else ():
        if "power" in w.flags and want[t] - have[t] <= sum(1 for f in w.flags if f.startswith(f"equal:{t}:")):   # LIMITS: equal records
            want[t] = have[t]
        elif "power" in w.flags and any(t in m and any(f"equal:{x}:" in f for f in w.flags for x in m[m.index(t) + 1:]) for m in lists.values()):
            want[t] = have[t]                                    # and what stands before the equal one is taken for rewritten
    want = +want
    if have != want:
        kind = "I2" if any(have[t] < n for t, n in Counter(others).items()) or toks[:len(slots)] != slots else "I3"
        if kind == "I3" and have[ZERO] == 0 and any(want[t] > have[t] and t in others for t in want):
            kind = "I2/I3"
        raise Violation(f"{kind}: {path} holds {toks}, expected {sorted(want.elements())} (others wrote {others}, decided {sorted(done)})")
    if toks[:len(slots)] != slots:
        raise Violation(f"I2: the records that were there changed: {toks}, expected first {slots}")
    for t, m in lists.items():
        if not CUR.strict and "power" in w.flags and any(f"equal:{x}:" in f for f in w.flags for x in m):
            continue                                             # LIMITS: equal records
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
            c, lost, rews, uncut, full, old = dur, [], [], False, dur, False
            for k, op in zip(keep, pend):
                old = old or (typ == "d" and op[:2] == ("l", 0) and not k)
                k = k and not old                                # a cut to nothing that is lost: what was written later stands in new blocks, and the file has the old ones
                if typ == "u":
                    if k and op[0] == "a" and (len(c) < op[1] or c[:op[1]] != full[:op[1]]):
                        c = c[:op[1]] + (HOLE,)                  # the check of a unit rests on the one before it, and that is another one here
                    elif k:
                        c = c[:op[1]] + (op[2],) + (c[op[1] + 1:] if c[op[1]:op[1] + 1] == (op[2],) else ()) if op[0] == "a" else c[:op[1]]
                    full = overlay_units(full, op)
                elif op[0] == "recut":
                    k = k or any(q and o[0] == "l" for q, o in zip(keep, pend))   # a later length is not on the medium without the cut before it
                    c, uncut = overlay(c, op) if k else c, not k
                elif op[0] == "l" and not k:
                    uncut = True
                elif k and op[-1] == "O" and (uncut or op[1] < (c.index("#m") if "#m" in c else 0)):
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
    per = [(uid, file_after_power(v[0], v[3], v[4])) for uid, v in sorted(w.ino.items()) if v[4] or uid in w.gone]
    hist = {}
    for path, uid in w.np:
        hist.setdefault(path, [w.dnames.get(path)]).append(uid)
    names = [(p, list(dict.fromkeys(h))) for p, h in sorted(hist.items())]
    base = w.clone()
    for who in "ABEFO":
        base.kill(who)
    base.np, base.flags, base.names = (), base.flags | {"power"}, dict(w.dnames)
    base.boot, base.gone = w.boot + 1, frozenset()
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
            if x.exc.get(uid):
                x.exc[uid] = tuple(i for i in x.exc[uid] if i < len(c) and c[i] == ZERO or (i < len(c) and c[i] == NL))
            if t == "d" and "#m" in c:
                since = [int(f.split(":")[2]) for f in x.flags if f.startswith(f"since:{uid}:")]
                x.flags -= {f"cut:{uid}"}                        # the cut was lost
                if uid in w.gone and since:                      # and with it what others wrote over that content since, if a sync that was refused let it through
                    x.flags |= {f"lost:{o[0]}:{o[2]}" for o in x.out.get(uid, ()) if o[2] > since[0]}
                    x.out[uid] = tuple(o for o in x.out.get(uid, ()) if o[2] <= since[0])
            if lost:
                gone = {o + i for o, k in lost for i in range(k)}
                x.flags |= {f"lost:{o[0]}:{o[2]}" for o in x.out.get(uid, ()) if o[1] in gone}
                x.out[uid] = tuple(o for o in x.out.get(uid, ()) if o[1] not in gone)
                x.exc[uid] = tuple(sorted(set(x.exc.get(uid, ())) | {g for g in gone if g < len(c) and c[g] == ZERO}))
            for slot, cells in rews if not any(op[-1] == "again" for op in w.ino[uid][4]) else ():   # else ours may have carried it: it is "?" below
                x.rew = tuple(r for r in x.rew if not (r[0] == uid and r[1] == slot and not isinstance(r[2], str) and rec(r[3]) == cells))
        for uid, v in w.ino.items():
            for op in v[4]:
                if op[-1] == "RW":
                    x.rew = tuple(q[:5] + ("?",) if q[0] == uid and q[1] == op[1] // 2 and not isinstance(q[2], str) and rec(q[3]) == op[2] else q for q in x.rew)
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
                 links=None, handle=False, open_line=False, tool_tokens=("z1", "z2"), budget=(2, 1, 1), deep=((2, 2, 2), (3, 1, 1)), may_tell=False,
                 dir_there=False, faults=("die", "refuse", "power"), strict=False, short_log=False, mixed=False, in_parts=False):
        self.name, self.program, self.events, self.kind, self.init, self.kinit = name, program, events or {}, kind, init, kinit
        self.files, self.stores, self.absent, self.links, self.handle = files, stores, absent, links or {}, handle
        self.open_line, self.tool_tokens, self.budget, self.deep, self.may_tell = open_line, tool_tokens, budget, deep, may_tell
        self.faults, self.dir_there, self.strict, self.short_log = faults, dir_there, strict, short_log
        self.in_parts = in_parts                                 # a section is two writes, and others can look between them
        self.mixed = mixed                                       # every limit is let through but this one
        self.paths = tuple(files) + tuple(stores) + tuple(absent)
        self.home, self.shared = {}, bool(self.events)           # the sharing mode: whether others may write to the file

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
            w.link(dpath(self.paths[0]) + "/log-99.99", w.new("u", "X", content=(("G", (99, 99), 0),)), durable=True)
            w.locks[f"user:{dpath(self.paths[0])}/log-99.99|X"] = "X"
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
            plans = [()]
            for plan in plans:                                   # the first run counts the operations; a run that went on after a fault adds a further one
                x = w.clone()
                x.bud = (bud[0] - sum(1 for p in plan if p[1]), bud[1] - sum(1 for p in plan if p[2]), bud[2])
                CTL = Ctl(plan, off=who is None)
                results, ended = [x], False
                if any(p[1] in ("refuse", "part") for p in plan):
                    x.flags |= {"refused"}
                step = name + (" (" + ", ".join(f"{p[2] or p[1]} at {p[0]}" for p in plan) + ")" if plan else "")
                try:
                    if act is None:
                        raise Power()
                    act(x)
                    if who == "E":
                        x.kill("E")
                except Died:
                    x.kill(who)
                    ended = True
                except Power:
                    results, ended = after_power(x), True
                except Blocked:
                    results, ended = [], bool(plan)
                except Refused:
                    x.kill(who)
                except Violation as v:
                    return len(seen), runs, f"{v}  [{trail(path, step)}]"
                runs += 1
                if who is not None and not ended and not CTL.blocked:
                    after = plan[-1][0] if plan else 0
                    if x.bud[0]:
                        plans += [plan + ((j, k, None),) for j in range(after + 1, CTL.n + 1) for k in sc.faults]
                        plans += [plan + ((j, "part", None),) for j in CTL.spaces if j > after and "refuse" in sc.faults]
                    if x.bud[1]:
                        plans += [plan + ((j, None, e),) for j in range(after + 1, CTL.n + 1) for e in sc.events]
                for r in results:
                    k = key_of(r)
                    if k not in seen:
                        seen.add(k)
                        stack.append((r, (step, path)))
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
    Scenario("append one record, two of others", [W1, END], {"G writes a1": ev_append(G, "a1"), "G writes o1": ev_append(G, "o1")}, links=LINK, budget=(1, 2, 1), deep=(2, 2, 2)),
    Scenario("append equal records", [W1, W1, END], {"O writes a1": ev_append(H, "a1")}, handle=True, budget=(2, 2, 2)),
    Scenario("append, line sequential", [W1, W2, END], {"G writes o1": ev_append(G, "o1"), "G writes a1": ev_append(G, "a1"),
             "G writes an empty line": ev_append(G, "")}, links=LINK, kind="line", budget=(1, 1, 1)),
    Scenario("append, the file ends in an open line", [W1, W2, END], {"G writes o1": ev_append(G, "o1"), "G writes a1": ev_append(G, "a1")},
             links=LINK, kind="line", open_line=True, budget=(1, 1, 1), deep=(2, 1, 2)),
    Scenario("append to an empty file", [W1, W2, END], {"G writes o1": ev_append(G, "o1"), "G writes a1": ev_append(G, "a1")}, links=LINK, init=()),
    Scenario("append, then the record is rewritten", [W1, W2, END], {"O rewrites 2": ev_rewrite(H, 2, "q1"), "O rewrites 3": ev_rewrite(H, 3, "q1")}, handle=True),
    Scenario("two transactions in one log", [W1, ("CM",), W2, END], {"O writes a1": ev_append(H, "a1")}, handle=True),
    Scenario("append, the file is cut", [W1, W2, END], {"cut to 2 records": ev_tool("cut", "F", 4), "cut to 1": ev_tool("cut", "F", 2), "cut to 3": ev_tool("cut", "F", 6),
             "O writes o1": ev_append(H, "o1")}, handle=True),
    Scenario("append, records with binary zeros", [("W", "F", "a0"), W2, END], {"G writes o0": ev_append(G, "o0"), "G writes 0p": ev_append(G, "0p")}, links=LINK, budget=(2, 1, 2)),
    Scenario("append, ours last with a binary zero", [W1, ("W", "F", "a0"), END], {"G writes o0": ev_append(G, "o0"), "G writes 0p": ev_append(G, "0p")}, links=LINK, budget=(2, 1, 2)),
    Scenario("append, another name sets a field of ours to zero", [W1, W2, END], {"G rewrites 2": ev_rewrite(G, 2, "=a1"), "G rewrites 3": ev_rewrite(G, 3, "=a2")}, links=LINK, faults=("die", "refuse")),
    Scenario("append, records with a length word", [W1, W2, END], {"G writes o0": ev_append(G, "o0"), "G writes a longer one": ev_append(G, "+p"), "G writes zeros": ev_append(G, "Z")},
             links=LINK, kind="var", init=("c1",), budget=(1, 1, 1), deep=(2, 1, 2)),
    Scenario("append, a record with a length word that the power tears", [W1, W2, END], {"G writes o0": ev_append(G, "o0")}, links=LINK, kind="var", init=("c1",), faults=("refuse", "power"), strict=True,
             budget=(2, 1, 1), deep=(3, 1, 2)),
    Scenario("append, and a program that dies in its WRITE of a record with a length word", [W1, W2, END], {"G dies in o0": ev_tear(G, "o0", 3), "G writes p0": ev_append(G, "p0")}, links=LINK, kind="var",
             init=("c1",), budget=(1, 1, 1), deep=(2, 2, 2)),
    Scenario("append one record, two of others with a length word", [W1, W2, END], {"G writes o0": ev_append(G, "o0"), "G writes zeros": ev_append(G, "Z")},
             links=LINK, kind="var", init=("c1",), budget=(1, 2, 2)),
    Scenario("append, given back, then an equal record and the power", [W1, W2, END], {"O writes a1": ev_append(H, "a1")}, handle=True, init=("c1",), faults=("refuse", "power"), strict=True, budget=(2, 1, 1), deep=(2, 1, 2)),
    Scenario("append, a torn space filled up", [W1, W2, END], {"G writes o1": ev_append(G, "o1")}, links=LINK, init=("c1",), budget=(3, 1, 0), faults=("die", "refuse")),
    # REWRITE and ROLLBACK
    Scenario("rewrite and append", [("RW", "F", 0, "b1"), W1, END], {"O rewrites 0": ev_rewrite(H, 0, "q1"), "O writes o1": ev_append(H, "o1")}, handle=True),
    Scenario("rewrite twice, two records", [("RW", "F", 0, "b1"), ("RW", "F", 0, "b2"), ("RW", "F", 1, "b3"), END], {"O rewrites 1": ev_rewrite(H, 1, "q1")}, handle=True),
    Scenario("ROLLBACK, then more", [W1, ("RW", "F", 0, "b1"), ("RB",), W2, END], {"O writes o1": ev_append(H, "o1")}, handle=True),
    # OPEN OUTPUT, creation, DELETE FILE
    Scenario("OPEN OUTPUT of a file that exists", [("OO", "F"), W1, END], {"G writes o1": ev_append(G, "o1"), "G writes c1": ev_append(G, "c1")}, links=LINK, budget=(2, 1, 0)),
    Scenario("OPEN OUTPUT of a file of one record", [("OO", "F"), W1, END], {"G writes c1": ev_append(G, "c1"), "G rewrites 0": ev_rewrite(G, 0, "q1")}, links=LINK, init=("c1",), budget=(1, 2, 2), deep=(2, 2, 2)),
    Scenario("OPEN OUTPUT, refused, and a power failure", [("OO", "F"), W1, END], {"G writes o1": ev_append(G, "o1"), "G writes o2": ev_append(G, "o2")}, links=LINK, init=("c1",), budget=(1, 2, 0), deep=(2, 2, 1), faults=("refuse", "power")),
    Scenario("OPEN OUTPUT, no record", [("OO", "F"), END], {"G writes o1": ev_append(G, "o1")}, links=LINK, budget=(2, 1, 1)),
    Scenario("OPEN OUTPUT of an empty file", [("OO", "F"), W1, END], {"G writes o1": ev_append(G, "o1")}, links=LINK, init=(), budget=(2, 1, 2)),
    Scenario("OPEN OUTPUT, line sequential", [("OO", "F"), W1, END], {"G writes o1": ev_append(G, "o1")}, links=LINK, init=("c1",), kind="line", budget=(1, 1, 1), deep=(2, 1, 2)),
    Scenario("OPEN OUTPUT, another rewrites both ends", [("OO", "F"), W1, END], {"G rewrites 0": ev_rewrite(G, 0, "q1"), "G rewrites 1": ev_rewrite(G, 1, "q2")}, links=LINK, budget=(1, 2, 2)),
    Scenario("OPEN OUTPUT beside a program that reads and rewrites", [("OO", "F"), W1, END], {"O opens F": ev_open("F"), "O reads 0": ev_read(0), "O rewrites it": ev_rewrite_read("q1"),
             "O dies": ev_kill_open("O")}, budget=(1, 3, 1), deep=(2, 4, 2)),
    Scenario("OPEN OUTPUT beside a program that appends", [("OO", "F"), W1, ("CM",), W2, END], {"O opens F": ev_open("F"), "O writes o1": ev_append(H, "o1")}, init=("c1",), budget=(1, 2, 1), deep=(2, 2, 2)),
    Scenario("a REWRITE beside another run unit's OPEN OUTPUT", [("RW", "F", 0, "b1"), END], {"B opens output": ev_b_output("F"), "B commits": ev_b_replaces("F", "b9"), "B commits c1": ev_b_replaces("F", "c1"), "B dies": ev_kill("B")},
             init=("c1",), budget=(1, 3, 1), deep=(2, 3, 2)),
    Scenario("append, then OPEN OUTPUT", [W1, ("RW", "F", 0, "b1"), ("OO", "F"), W2, END], {"entry F": ev_entry("F")}, budget=(2, 1, 1)),
    Scenario("DELETE FILE", [("DF", "F"), END], {"G writes o1": ev_append(G, "o1")}, links=LINK, budget=(2, 2, 2)),
    Scenario("DELETE FILE, a new file with the number", [("DF", "F"), END], {"a file is put there": ev_tool("put", "F")}, budget=(2, 1, 2)),
    Scenario("DELETE FILE, then OPEN OUTPUT", [("DF", "F"), ("OO", "F"), W1, END], budget=(2, 0, 2)),
    Scenario("creation", [("NEW", "F"), W1, END], {"O opens F": ev_open("F"), "O writes o1": ev_append(H, "o1"), "O visits F": ev_visit("F", "o1")}, files=(), absent=("F",), budget=(1, 2, 1), deep=(2, 2, 2)),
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
    Scenario("a second transaction on the file", [W1, END], {"B commits": ev_b("F", ("W", "b9")), "B ends": ev_b_ends, "B dies": ev_kill("B")}, budget=(1, 2, 1), deep=(2, 2, 2)),
    Scenario("append, then rewritten by another name", [W1, W2, END], {"G rewrites 2": ev_rewrite(G, 2, "q1"), "G rewrites 3": ev_rewrite(G, 3, "q1")}, links=LINK),
    Scenario("rewrite, and by another name", [("RW", "F", 0, "b1"), W1, END], {"G rewrites 0": ev_rewrite(G, 0, "q1"), "G sets a field to zero": ev_rewrite(G, 0, "=b1")}, links=LINK),
    Scenario("rewrite, set back by a program that has the file open", [("RW", "F", 0, "b1"), END], {"O sets it back": ev_rewrite(H, 0, "c1")}, handle=True, faults=("die", "refuse"), strict=True),
    Scenario("one empty line, a program that had the file open", [("W", "F", ""), END], {"O writes an empty line": ev_append(H, ""), "O writes o1": ev_append(H, "o1")},
             handle=True, kind="line", init=("c1",), faults=("die", "refuse"), strict=True, budget=(2, 2, 2)),
    Scenario("one empty line and the power", [("W", "F", ""), ("CM",), ("W", "F", ""), END], {"O writes o1": ev_append(H, "o1"), "G writes o1": ev_append(G, "o1")},
             handle=True, links=LINK, kind="line", init=("c1",)),
    Scenario("the log begins anew", [W1, ("CM",), W2, ("RW", "F", 0, "b1"), ("CM",), W1, END], {"O writes o1": ev_append(H, "o1"), "G rewrites 0": ev_rewrite(G, 0, "q1")},
             handle=True, links=LINK, init=("c1",), short_log=True, budget=(1, 1, 1), deep=(2, 1, 2)),
    Scenario("the log of a created file begins anew", [("NEW", "F"), ("CM",), W1, END], {"entry F": ev_entry("F")}, files=(), absent=("F",), short_log=True, budget=(2, 1, 1), deep=(3, 1, 2)),
    Scenario("the first participant's log begins anew", [W1, ("W", "F2", "a2"), ("CM",), W2, END], {"entry F2": ev_entry("F2")}, files=("F", "F2"), init=("c1",), short_log=True, budget=(1, 0, 1), deep=(2, 0, 2)),
    Scenario("two transactions, line sequential", [W1, ("CM",), W2, END], {"O writes o1": ev_append(H, "o1")}, handle=True, kind="line", init=("c1",), budget=(1, 1, 1), deep=(2, 2, 1)),
    Scenario("two run units append in turn", [W1, ("CM",), W2, END], {"B commits": ev_b("F", ("W", "b9")), "B dies": ev_kill("B"), "G writes o1": ev_append(G, "o1")},
             links=LINK, init=("c1",), budget=(1, 2, 0), deep=(2, 2, 1)),
    Scenario("two run units rewrite one record", [("RW", "F", 0, "b1"), ("CM",), ("RW", "F", 0, "b2"), END],
             {"B rewrites": ev_b("F", ("RW", 0, "x1")), "O rewrites": ev_rewrite(H, 0, "q1")}, handle=True, init=("c1",), budget=(2, 2, 1), deep=(2, 3, 2)),
    Scenario("two run units, one record set back", [("RW", "F", 0, "b1"), ("CM",), W1, END],
             {"B sets back": ev_b("F", ("RW", 0, "c1")), "B sets it to b1": ev_b("F", ("RW", 0, "b1"))}, init=("c1",), budget=(1, 2, 1), deep=(2, 2, 1)),
    Scenario("two run units, a file cut between", [W1, ("CM",), W2, END], {"B commits": ev_b("F", ("W", "b9")), "cut to 1": ev_tool("cut", "F", 2), "cut to 2": ev_tool("cut", "F", 4)},
             init=("c1",), budget=(1, 2, 1), deep=(2, 2, 1)),
    Scenario("two run units, a file replaced between", [W1, ("CM",), W2, END], {"B commits": ev_b("F", ("W", "b9")), "replaced": ev_tool("replace", "F")}, init=("c1",), budget=(1, 2, 0), deep=(2, 2, 1)),
    Scenario("power, then another name", [W1, ("RW", "F", 0, "b1"), ("CM",), W2, END], {"G writes o1": ev_append(G, "o1"), "G writes a1": ev_append(G, "a1"), "G rewrites 0": ev_rewrite(G, 0, "q1")},
             links=LINK, init=("c1",), budget=(1, 2, 1), deep=(2, 1, 2)),
    Scenario("two entry steps at once", [W1, ("RW", "F", 0, "b1"), END], {"entry F": ev_entry("F"), "O writes o1": ev_append(G, "o1"),
             "F is written anew": ev_new_content("F", ("c1", "z2"))}, links=LINK, budget=(2, 1, 2), tool_tokens=("c1", "z2")),
    Scenario("creation, two entry steps", [("NEW", "F"), W1, END], {"entry F": ev_entry("F")}, files=(), absent=("F",), budget=(2, 1, 2)),
    # one COMMIT over several files
    Scenario("two plain files", [W1, ("W", "F2", "a2"), END], {"O writes a1": ev_append(H, "a1"), "entry F2": ev_entry("F2")}, files=("F", "F2"), handle=True, init=("c1",), budget=(1, 1, 2), deep=(2, 1, 2)),
    Scenario("a plain and a keyed file", [W1, ("KW", "K", "a2"), END], {"K written": ev_store_write("K", "o1"), "entry F": ev_entry("F")}, stores=("K",), init=("c1",), budget=(1, 1, 2), deep=(2, 1, 2)),
    Scenario("two keyed files", [("KW", "K", "a1"), ("KW", "K2", "a2"), END], {"KG written": ev_store_write("KG", "o1")}, files=(), stores=("K", "K2"), links={"KG": "K"}, budget=(2, 1, 2)),
    Scenario("one keyed file", [("KW", "K", "a1"), END], {"K written": ev_store_write("K", "o1")}, files=(), stores=("K",), faults=("die", "power")),
    Scenario("a created and a removed file", [("NEW", "F"), ("DF", "F2"), END], {"entry F": ev_entry("F")}, files=("F2",), absent=("F",), init=("c1",), budget=(1, 1, 1), deep=(2, 1, 2)),
    Scenario("two files, the first out of reach", [W1, ("KW", "K", "a2"), END], {"unmounted": ev_tool("unmount", "F"), "mounted": ev_tool("mount", "F")}, stores=("K",), init=("c1",), budget=(1, 2, 3)),
    Scenario("two transactions over two files", [W1, ("W", "F2", "a2"), ("CM",), ("W", "F2", "a3"), ("RW", "F", 0, "b1"), END], {}, files=("F", "F2"), init=("c1",), budget=(1, 0, 2), deep=(2, 0, 2)),
    Scenario("another program asks the log in the middle of a section", [W1, END], {"B decides and dies": ev_b_decides(("F", "W", "b9"), ("F2", "W", "b8")), "entry F2": ev_entry("F2")},
             files=("F", "F2"), init=("c1",), in_parts=True, budget=(1, 2, 1), deep=(2, 2, 2)),
    # a keyed file replaced
    Scenario("OPEN OUTPUT of a keyed file", [("KOO", "K", ("a1",)), END], {"KG written": ev_store_write("KG", "o1")}, files=(), stores=("K",), links={"KG": "K"}, budget=(2, 1, 2)),
    Scenario("a keyed file replaced beside a plain one", [("KOO", "K", ("a1",)), W1, END], {"KG written": ev_store_write("KG", "o1")}, stores=("K",), links={"KG": "K"}, init=("c1",), budget=(1, 1, 2), deep=(2, 1, 2)),
]
BY_NAME = {s.name: s for s in SCENARIOS}
APP_H, APP_G, APP_1, APP_L = (SCENARIOS[i].name for i in (0, 1, 2, 4))

# mutation -> (what it leaves out, the scenarios each of which must catch it, the invariant that must fall)
MUTATIONS = {
    "decision-not-synced": ("the log is not synced with the decision", (APP_G, "two plain files"), "I"),
    "log-name-not-synced": ("the log's name and its directory's are not synced before it decides", (APP_G,), "I"),
    "no-space": ("the records are written with no space made before", (APP_H,), "I"),
    "ignore-X": ("the redo asks the tag and the content, never X", (APP_1,), "I"),
    "one-byte-true": ("the space for a list of one byte is made with the true byte", ("one empty line, a program that had the file open",), "I"),
    "open-line-unasked": ("who finds an open line at the end ends it without asking for an unfinished COMMIT", ("one empty line, a program that had the file open",), "I3"),
    "V-beats-X": ("a V before the last X still says that the space was given back", ("append, refused twice and killed",), "I"),
    "leave-the-unfinished": ("an unfinished record of another program stays where the records of a COMMIT go behind it", ("append, and a program that dies in its WRITE of a record with a length word",), "I"),
    "keep-the-torn-space": ("space that was made in part is not cut", (APP_G,), "I"),
    "overwrite-changed": ("the redo writes over a record another program changed", ("append, then rewritten by another name",), "I"),
    "give-back-untold": ("the space is cut off with no unit V", (APP_1,), "I"),
    "give-back-not-synced": ("others may append before the cut of the given back space is durable", ("append, line sequential",), "I"),
    "give-back-not-durable": ("the log does not say for good that the space was given back", ("append, given back, then an equal record and the power",), "I"),
    "torn-tag-kept": ("a tag that was written in part and filled up by another writer is taken for whole", ("append, a torn space filled up",), "I"),
    "others-not-durable": ("the mark gets a new place behind others' records that are not durable", ("OPEN OUTPUT, refused, and a power failure",), "I2"),
    "given-back-again": ("after a refused sync the places of a space that was given back are written again too", ("one empty line and the power",), "I"),
    "looked-at-late": ("when X is refused the space is given back with no look at its records", ("append, then rewritten by another name",), "I"),
    "give-back-unlocked": ("the space is cut while another may rewrite a record in it", ("append, then rewritten by another name",), "I"),
    "S-not-synced": ("space with a new place is made before the log knows the place", (APP_1, "OPEN OUTPUT of a file that exists"), "I"),
    "act-on-the-cache": ("the entry step acts on a log it did not sync first", ("rewrite twice, two records",), "I"),
    "no-second-write": ("after a refused sync only what is new is written before the next one", (APP_G, "two transactions in one log"), "I"),
    "K-before-the-sync": ("the log is forgotten before the data is synced", (APP_G,), "I"),
    "removed-untold": ("the log's removal may outrun its K", ("two entry steps at once",), "I"),
    "no-Y": ("a finished section is not marked", ("two run units rewrite one record",), ""),
    "trust-Y": ("a section that was finished before the power failure is not done again", ("two run units append in turn",), "I"),
    "redo-the-last-only": ("only the last section is done again after a power failure", ("two run units append in turn",), "I"),
    "others-not-logged": ("what others appended between two sections is not in the log", ("two transactions, line sequential",), "I"),
    "base-not-synced": ("what the file held is not durable when its log begins", ("append, the file ends in an open line",), "I"),
    "before-not-synced": ("a REWRITE over a record somebody else rewrote is decided before that one is durable", ("two run units rewrite one record",), "I"),
    "never-move": ("the redo after a power failure leaves the places somebody else wrote into", ("power, then another name",), "I3"),
    "cut-inside": ("the redo cuts zeros at the end of the file that belong to another's record", ("append, records with a length word",), "I"),
    "length-proves": ("a length word like ours counts as a byte that only the completing can have written", ("append one record, two of others with a length word",), "I"),
    "zeros-everywhere": ("binary zeros count as ours in a record that was only rewritten", ("rewrite, and by another name",), "I2"),
    "overwrite-completed": ("the redo looks again at the records the dead owner had completed", ("append, another name sets a field of ours to zero",), "I"),
    "redo-unlocked": ("the redo after a power failure does not hold the record it completes", ("append, then rewritten by another name",), "I"),
    "redo-on-the-cache": ("the records that move are decided before what stands before them is durable", (APP_G,), "I"),
    "redo-over-a-later-change": ("the redo after a power failure writes over what somebody rewrote since", ("two run units rewrite one record",), "I2"),
    "cut-unnoticed": ("a file that was cut is not noticed by the next COMMIT", ("two run units, a file cut between",), "I"),
    "rewrite-blindly": ("W is written whatever stands there", ("rewrite, and by another name",), "I2"),
    "rewrite-unlocked": ("the redo of a REWRITE does not hold the record", ("rewrite, and by another name",), "I2"),
    "rewrite-does-not-ask": ("a REWRITE outside a transaction does not ask for an unfinished COMMIT", ("rewrite, set back by a program that has the file open",), "I2"),
    "cut-others": ("OPEN OUTPUT's cut takes records that others wrote behind the old content", ("OPEN OUTPUT of a file that exists",), "I2"),
    "store-cut-others": ("OPEN OUTPUT of a keyed file takes records written since the OPEN", ("OPEN OUTPUT of a keyed file",), "I2"),
    "no-mark": ("the old content is cut with no mark behind it", ("OPEN OUTPUT of a file of one record",), "I"),
    "mark-not-synced": ("the log says that the mark was written before it is durable", ("OPEN OUTPUT of a file of one record",), "I"),
    "m-not-synced": ("the cut may be durable before the log knows of the mark", ("OPEN OUTPUT of a file of one record",), "I"),
    "cut-not-synced": ("the new content may be durable before the cut is", ("OPEN OUTPUT of a file that exists",), "I"),
    "replaced-untold": ("the note of the OPEN OUTPUT does not say that the content was replaced", ("OPEN OUTPUT beside a program that reads and rewrites",), "I2"),
    "replaced-unasked": ("a REWRITE does not ask whether the record it read is gone", ("OPEN OUTPUT beside a program that reads and rewrites",), "I2"),
    "old-rewrites-kept": ("a COMMIT writes a REWRITE into content that replaced the record's", ("a REWRITE beside another run unit's OPEN OUTPUT",), "I"),
    "no-identity-check": ("the redo asks the path only", ("append, then a tool", "creation, then a tool"), "I"),
    "identity-by-number": ("a file is known by its number alone", ("DELETE FILE, a new file with the number", "creation, then a tool"), "I4"),
    "remove-nonempty": ("the created file is removed whatever it holds", ("creation",), "I2"),
    "remove-while-open": ("the created file is removed while another program has it open", ("creation", "creation, ROLLBACK"), "I2"),
    "created-name-not-synced": ("the COMMIT is decided before the created file's name is durable", ("creation beside another's lock directory",), "I3"),
    "note-alone": ("the note of a creation is believed although the log holds the decision", ("creation, no record",), "I3"),
    "note-removal-not-synced": ("the note of a creation may come back after its log went", ("creation, no record", "the log of a created file begins anew"), "I3"),
    "refused-sync-ignored": ("the refused deciding unit is left in the log and the COMMIT reported as failed", (APP_G,), "I"),
    "prepare-not-synced": ("the decision is made before a participant is prepared", ("a plain and a keyed file", "two plain files"), "I3"),
    "coordinator-forgets": ("the first participant's log goes before the others have their own copy of the answer", ("two plain files", "two keyed files", "the first participant's log begins anew"), "I3"),
    "asker-cuts": ("who asks the first participant's log, without its lock, cuts what stands behind its last whole unit", ("another program asks the log in the middle of a section",), "I"),
    "missing-means-undecided": ("a log that cannot be reached means: not decided", ("two files, the first out of reach",), "I3"),
}

# What the protocol does not give: each must be seen to fail, so that the text states what is so. name -> (scenario, expected)
LIMITS = {
    "kill: a record set back to its old value by another name while the COMMIT was unfinished": (
        Scenario("limit: set back", [("RW", "F", 0, "b1"), END], {"G sets it back": ev_rewrite(G, 0, "c1")}, links=LINK, budget=(1, 1, 2), faults=("die",), strict=True), "I2"),
    "kill: a part of the record that was completed last is set to zeros by another name": (
        Scenario("limit: set to zero", [W1, W2, END], {"G rewrites 2": ev_rewrite(G, 2, "=a1")}, links=LINK, budget=(2, 1, 1), faults=("die", "refuse"), strict=True), "I"),
    "kill: a transaction of one empty line, and another NAME appends before it is whole": (
        Scenario("limit: one byte", [("W", "F", ""), END], {"G writes o1": ev_append(G, "o1")}, links=LINK, kind="line", budget=(1, 1, 2), faults=("die",), strict=True), "I3"),
    "power: another's record equal to ours at the place of ours before the redo": (
        Scenario("limit: equal", [W1, END], {"G writes a1": ev_append(G, "a1")}, links=LINK, budget=(1, 1, 2), faults=("power",), strict=True), "I2"),
    "power: a line of ours torn, and another program's line behind it before the redo": (
        Scenario("limit: torn line", [W1, END], {"G writes o1": ev_append(G, "o1")}, links=LINK, kind="line", budget=(1, 1, 2), faults=("power",), strict=True), "I3"),
    "refusal, kill and power: a line written over space whose giving back never reached the medium": (
        Scenario("limit: mixed line", [W1, W2, END], {"G writes o1": ev_append(G, "o1")}, links=LINK, kind="line", budget=(3, 1, 1), mixed=True), "I"),
    "power: a record of ours rewritten outside a transaction, that is kept and all behind it lost": (
        Scenario("limit: rewritten", [W1, W2, ("CM",), W1, END], {"O rewrites": ev_rewrite(H, 2, "q1")}, handle=True, budget=(1, 1, 2), faults=("power",), strict=True), "I"),
    "power: a record rewritten outside a transaction, back to a value it had since the last checkpoint": (
        Scenario("limit: set back, power", [("RW", "F", 0, "b1"), ("CM",), W1, END], {"O sets it back": ev_rewrite(H, 0, "c1")}, handle=True, budget=(1, 1, 2), faults=("power",), strict=True), "I2"),
    "kill: space that was to be given back after a refusal, and a tool that cuts the file inside it": (
        Scenario("limit: cut in the space", [W1, W2, END], {"cut to 3": ev_tool("cut", "F", 6)}, budget=(2, 1, 1), faults=("die", "refuse"), strict=True), "I3"),
}

SCENARIOS.append(Scenario("append, a refusal in the space", [W1, W2, END], {"G writes o1": ev_append(G, "o1")}, links=LINK, budget=(2, 1, 1)))
BY_NAME[SCENARIOS[-1].name] = SCENARIOS[-1]
SCENARIOS.append(Scenario("append, refused twice and killed", [W1, W2, END], {}, budget=(3, 0, 1), deep=(4, 0, 2), faults=("die", "refuse")))
BY_NAME[SCENARIOS[-1].name] = SCENARIOS[-1]


# ----------------------------------------------------------------------------------------------------------------------
# Running it
# ----------------------------------------------------------------------------------------------------------------------
def job(task):
    """One search in a worker process: (kind, name, scenario, budget) -> (task, states, runs, violation, lock edges, seconds)."""
    global MUT
    kind, name, scenario, budget = task
    MUT = frozenset({name} if kind == "mutation" else ())
    EDGES.clear()
    t0 = time.time()
    sc = LIMITS[name][0] if kind == "limit" else BY_NAME[scenario]
    try:
        states, runs, bad = explore(sc, budget)
    except (IndexError, KeyError, TypeError, ValueError, AttributeError, RecursionError):        # the protocol fell over: a finding like any other
        states, runs, bad = 0, 0, "E: " + traceback.format_exc()[-700:]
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
        for (kind, name, scenario, b), s, r, bad, e, secs in pool.imap_unordered(job, tasks):
            states, runs = states + s, runs + r
            if kind == "scenario":
                edges |= {(a.split(" ")[0], b.split(" ")[0]) for a, b in e}
                if (c := cycle(e)) and not bad:
                    bad = "L: the locks can be waited for in a circle: " + " > ".join(c)
                ok = bad is None
                line = f"{'OK   ' if ok else 'FAIL '} {scenario} {b}: {s:,} states, {r:,} runs, {secs:.1f} s" + ("" if ok else f"\n      {bad}")
            else:
                want = MUTATIONS[name][2] if kind == "mutation" else LIMITS[name][1]
                ok = bad is not None and bad.startswith(want)
                line = f"{'RED  ' if ok else 'FAIL '} {kind} {name}" + (f" on '{scenario}'" if scenario else "") + f" ({secs:.1f} s): {bad or 'nothing found'}"
            failures += not ok
            if verbose or not ok:
                print(line, flush=True)
    if edges:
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
    ap.add_argument("--costs", action="store_true", help="count the syncs of each COMMIT")
    ap.add_argument("--list", action="store_true", help="name the scenarios and mutations")
    ap.add_argument("--processes", type=int, default=4)
    args = ap.parse_args(argv)
    t0 = time.time()
    scenarios = [("scenario", "", s.name, b) for s in SCENARIOS for b in ((s.deep if isinstance(s.deep[0], tuple) else (s.deep,)) if args.deep else (s.budget,))]
    mutations = [("mutation", m, s, {"cut-unnoticed": (2, 2, 1), "give-back-not-synced": (2, 1, 1), "S-not-synced": (2, 2, 2), "given-back-again": (3, 1, 0), "looked-at-late": (3, 1, 1), "others-not-durable": (2, 2, 0)}.get(m)) for m, (_, ss, _) in MUTATIONS.items() for s in ss]
    if args.list:
        print("\n".join([s.name for s in SCENARIOS] + [f"mutation {m}: {v[0]}" for m, v in MUTATIONS.items()] + [f"limit: {x}" for x in LIMITS]))
        return 0
    if args.costs:
        costs()
        return 0
    if args.scenario is not None:
        budget = tuple(map(int, args.budget.split(","))) if args.budget else None
        tasks = [(k, n, s, budget or b) for k, n, s, b in scenarios if args.scenario in s]
    elif args.mutation:
        tasks = [t for t in mutations if t[1] == args.mutation]
    elif args.deep:
        tasks = scenarios
    elif args.self_test:
        tasks = scenarios + mutations + [("limit", x, "", None) for x in LIMITS]
    else:
        ap.print_help()
        return 2
    tasks.sort(key=lambda t: (t[0] != "scenario", -sum(t[3] or ())))
    failures = run_tasks(tasks, args.processes, verbose=True) if tasks else 1
    print(f"=== COMMIT MODEL: {'GREEN' if not failures else f'RED ({failures})'} in {time.time() - t0:.1f}s ===")
    return 0 if not failures else 1


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
