"""A GROUP OF A WAVE (kb/Work PB3728; docs/rearchitecture/DESIGN-orchestrator-loop.md section 16.3): its shape (Group:
its kind, notes, primary file and claim, letter, successor link, tier), the model and the cost it is planned at
(choose_model, group_cost, landing_cost; model_rules.json), the failed attempts at a note (failed_attempts), the instruction a finisher or a continuation is given
(finisher_pred, continuation_pred, branch_resume, replay_clause), the standing requirements of the campaigns its notes
belong to (group_requirements, kb/Work PB3359), and its rendering as a groups.json entry and a spec body (as_group_json,
body_of, sites_text, unpartitioned, title_of), the format make_dispatch_specs.py reads.

Its readers: the wave planner (plan_wave.py) and check_practices.py (group_requirements, campaign_requirements). In
the import DAG of section 16.10
(scripts/script_layering.py) it imports reports, inflight and clusters.
"""
from __future__ import annotations

import dataclasses
import pathlib
import re
import sys
from typing import TYPE_CHECKING, Any, Callable, Iterable, Mapping, Sequence

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
sys.path.insert(0, str(HERE.parent / "spec"))
import coord  # noqa: E402  (agent_model: the implementer's default model, from its agent definition)
import work  # noqa: E402  (tier_rank: the one tier order)
from reports import NEVER_STARTED, Report  # noqa: E402
from inflight import Claim  # noqa: E402
from clusters import Note, cluster_claim  # noqa: E402
from once_rule import without_repeats  # noqa: E402  (a pred states each sentence once: Group.absorb, join_preds)
if TYPE_CHECKING:
    from prune_worktrees import Replay  # noqa: E402  (a type only: the survey's replay record, finisher_pred's input)

def continuation_pred(reps: list[Report], shared: dict[str, list[str]]) -> str:
    """The pred of a group planned ONTO finished branches whose files it meets (kb/Work PB2807; PB4396, one step per
    file): merge each first (finisher_pred's merge rule: never a rebase, never a cherry-pick), so the work on those files
    is one line of history, orient from each report, and land ONCE: the dispatch ledger records the branches the group
    continues, and the branch survey holds each of them IN FLIGHT until the continuation lands it
    (prune_worktrees.chain_links). `shared` is {branch: the files the group shares}."""
    return ("CONTINUATION (one step per file, kb/Work PB4396; the file-set partition, PB2807): " + "; ".join(
        f"{r.slug} ({r.lead}) finished on branch {r.branch} (worktree {r.worktree or 'removed'}, head {r.head or '?'}), "
        f"which changes {', '.join(shared.get(r.branch or '', [])[:3])}" for r in reps)
        + ". Your work is planned ONTO those branches: before touching code, merge each of them into yours with `git merge <branch>` (never a rebase, never a cherry-pick), "
          "read each report's \"For the next implementer\" section, and build on its work. They land ONCE, with "
          "your branch: the branch survey holds each IN FLIGHT while this dispatch continues it, even one reviewed "
          "CLEAN (MANDATORY-PRACTICES O2), so your report covers their work too; write your own DEVLOG pending entry "
          "beside theirs, which the landing's stamp folds into the ONE entry (devlog.py stamp).")


@dataclasses.dataclass
class Group:
    kind: str                      # finisher | cluster
    notes: list[str]
    file: str                      # primary file ('' when unknown)
    files: list[str]
    pred: str = ""
    letter: str = ""
    after: str = ""
    model: str = ""
    why_model: str = ""
    cost: float = 0.0
    blocked_by: list[str] = dataclasses.field(default_factory=list)   # campaign: open blockers planned before it
    continues: list[str] = dataclasses.field(default_factory=list)    # the branches its pred merges or cherry-picks
    members: dict[str, list[str]] = dataclasses.field(default_factory=dict)   # {file: the members it changes there}
    tier: int | None = None        # campaign: the lowest tier of the clusters it holds (the placement order, PB3638)
    link: int = 0                  # its place in its DEPENDENCY chain: 0 heads it (wave.links_per_chain, PB3638)
    overflow: list[str] = dataclasses.field(default_factory=list)   # the notes of its file family it cannot hold: a
    #   later wave plans them ONTO its branch, and the chain lands once, with its last link (kb/Work PB4396)
    joins: dict[str, tuple[Report, list[str]]] = dataclasses.field(default_factory=dict)   # {branch: (its finished
    #   report, the files it shares with the group)}: the finished branches the group is planned ONTO. The planner
    #   records them and close_pred states them in ONE continuation_pred once the group is final, because a clause
    #   rendered per group would be rendered twice by the group that absorbs another

    def join(self, report: Report, shared: list[str]) -> None:
        """Plan the group ONTO `report`'s finished branch, which shares `shared` files with it (kb/Work PB4396)."""
        branch = report.branch or ""
        self.joins[branch] = (report, sorted({*self.joins.get(branch, (report, []))[1], *shared}))
        if branch not in self.continues:
            self.continues.append(branch)

    def absorb(self, other: "Group") -> None:
        """Take `other`'s work into this group (kb/Work PB4396, one step per file): its notes after this group's, its
        claim, its instruction (join_preds), the branches it continues and joins and its tier; a finisher's work makes
        this a finisher."""
        self.notes += [i for i in other.notes if i not in self.notes]
        self.take(other.claim)
        self.pred = join_preds(self.pred, other.pred)
        for report, shared in other.joins.values():
            self.join(report, shared)
        self.continues += [b for b in other.continues if b not in self.continues]
        self.overflow += [i for i in other.overflow if i not in self.overflow]
        self.tier = min(self.tier, other.tier, key=work.tier_rank)
        self.file = self.file or other.file
        if other.kind == "finisher":
            self.kind = "finisher"

    def close_pred(self, drain: bool) -> None:
        """State, ONCE, the clauses that belong to the finished group rather than to any group it absorbed (kb/Work
        PB4419): the CONTINUATION onto every finished branch it joined (continuation_pred) and, under --drain,
        DRAIN_CLAUSE. The planner calls it when the group is final, so an absorbed group's pred carries neither and
        the joined pred cannot say either twice."""
        if self.joins:
            shared = {b: files for b, (_, files) in self.joins.items()}
            self.pred = join_preds(self.pred, continuation_pred([r for r, _ in self.joins.values()], shared))
        if drain:
            self.pred = join_preds(self.pred, DRAIN_CLAUSE)

    @property
    def claim(self) -> Claim:
        """The group's declared set (Claim): `files`, each claimed whole unless `members` names its members."""
        return Claim.of(self.files, self.members)

    def take(self, claim: Claim) -> None:
        """Unite `claim` into the group's own (a file stays whole when either side claims it whole)."""
        merged = self.claim | claim
        self.files, self.members = sorted(merged.files), merged.member_lists()


def group_of_cluster(kind: str, ids: list[str], c: Mapping[str, Any], **kw: Any) -> Group:
    """A group on cluster `c`'s primary file and its claim (cluster_claim), at the cluster's tier."""
    claim = cluster_claim(c)
    return Group(kind, ids, c["file"], sorted(claim.files), members=claim.member_lists(), tier=c.get("tier"), **kw)


def letters():
    n = 0
    while True:
        n += 1
        s, k = "", n
        while k:
            k, r = divmod(k - 1, 26)
            s = chr(65 + r) + s
        yield s


def failed_attempts(nid: str, reports: Iterable[Report], live: Callable[[Report], bool]) -> int:
    """The failed attempts at a note (kb/Work PB6983): the reports naming it, as lead or as a rider of the group, that
    ended without landing its remaining work. Its caller asks only about a note that is still open, so a report whose
    branch landed counts too (a half landing). A NOT STARTED report (progress.answer_orphans: a queued dispatch whose
    runner died before it began, no worktree, branch or work) attempted nothing, so it has nothing to diagnose and is no
    attempt. `live(report)`: the report's work is still on its way to main (plan_wave.going_on), which is no attempt yet."""
    return sum(1 for r in reports if nid in r.notes and r.status != NEVER_STARTED and not live(r))



def design_route(g: Group, notes: dict[str, Note], ow: Mapping[str, Any]) -> str | None:
    """Why `routing.opus_when` sends the group to Opus, or None."""
    for f in [g.file, *g.files]:
        for pat in ow["file_patterns"]:
            if f and pat in f:
                return f"design-heavy file {f} ({pat})"
    for nid in g.notes:
        n = notes[nid]
        for pat in ow["area_patterns"]:
            if re.search(pat, n.area, re.I):
                return f"{nid} area {n.area}"
        for pat in ow["body_patterns"]:
            if re.search(pat, n.body):
                return f"{nid}: an open design question ({pat})"
    return None


def choose_model(g: Group, notes: dict[str, Note], rules: dict[str, Any]) -> tuple[str, str]:
    """The group's model and why: Opus where `routing.opus_when` routes it, else the implementer's default; raised to the
    `retry_model` a note's written diagnosis names when that one ranks higher in `routing.allowed` (cheapest first). A
    retry follows a diagnosis (kb/Work PB6983), so the diagnosis, never a count of attempts, decides the retry's model."""
    rt = rules["routing"]
    allowed = rt["allowed"]
    if why := design_route(g, notes, rt["opus_when"]):
        model = "opus"
    else:
        model, why = coord.agent_model("cobol-implementer"), "default"
        if model not in allowed:
            raise SystemExit(f"⛔ the model of .claude/agents/cobol-implementer.md, {model!r}, is not in model_rules.json routing.allowed")
    for nid in g.notes:
        if retry := notes[nid].retry_model:
            if retry not in allowed:   # the planner holds such a note (plan_wave.examine_wait): reaching here is a bug
                raise SystemExit(f"⛔ {nid}'s examination names retry_model {retry!r}, not in model_rules.json routing.allowed")
            if allowed.index(retry) > allowed.index(model):
                model, why = retry, f"{nid}'s examination names retry_model {retry}"
    return model, why


def group_cost(model: str, n_notes: int, rules: dict[str, Any]) -> float:
    c, cal = rules["cost"], rules["calibration"]
    return (c["per_group_tokens"][model] + c["per_note_tokens"][model] * n_notes) / cal["tokens_per_point"][model]


def landing_cost(rules: dict[str, Any]) -> float:
    """The points one group's landing costs: the enqueue unit's model turns for its branch (kb/Work PB3023)."""
    c = rules["cost"]
    return c["landing_tokens"] / rules["calibration"]["tokens_per_point"][c["landing_model"]]


#: THE SHARED RULES. A pred is two kinds of sentence: FACTS that name a branch, a note or a report, and
#: RULES the builder writes the same for every branch. When one group takes in another (Group.absorb, kb/Work PB4396) its
#: pred is joined with the other's, and a rule written once per pred is then written twice, which check_practices.py's
#: once-check refuses. So a builder declares a rule with `shared_rule`, and join_preds states each
#: declared rule ONCE, at the end, after every branch's facts; a rule so declared needs no second list, and the next
#: builder's rule is stated once the day it is declared. A sentence a builder repeats WITHOUT declaring it is still
#: stated once (join_preds drops a later copy), and the planner's drift test absorbs every kind of pred into every
#: other, so an undeclared one shows there as a facts-less orphan.
_SHARED: list[str] = []


def shared_rule(text: str) -> str:
    """Declare `text` a RULE: a sentence naming no branch, which a joined pred states once, at the end (join_preds)."""
    _SHARED.append(text)
    return text


def shared_rules() -> tuple[str, ...]:
    """Every declared rule, in declaration order (the planner's drift test reads it)."""
    return tuple(_SHARED)


FINISH_FIRST = "FINISH-FIRST: "   # the lead-in of a finisher's pred (a joined pred keeps each: a label, never a rule)

#: The branch classes whose unlanded commits a finisher cherry-picks onto main (prune_worktrees.py: CHECK is an unlanded
#: fix to existing files, UNLANDED a branch no other landed). finisher_pred appends UNLANDED_RULE for exactly these and the
#: rule names exactly these, so a fact "is CHECK" is covered by the rule that says what to do with it (review R1-1 of wave
#: 20261821 b: the rule said UNLANDED only).
CARRIED_CLASSES = ("UNLANDED", "CHECK")
#: Where a branch's fact says "cherry-pick ONLY those" (replay_clause, PB3170) the rules below take only those. A rule is
#: stated at the END of a joined pred, after every fact, so it says itself that the restriction qualifies it (review R1-2
#: of wave 20261821 b: the last instruction a finisher read said to pick all the commits).
CHERRY_PICK_SCOPE = (
    "(all of them, unless the sentence above that names the branch restricts it to ONLY some commits, and then only those: the "
    "others land from the branch that replays them, and a second copy would land twice)")
RESUME_RULE = shared_rule(
    "For each branch that carries unlanded work with no report, run "
    "`python tools/claude-skills/skills/agent-fleet/references/status_delta.py <its worktree>` if the worktree still "
    f"exists, read its STATUS.md, cherry-pick its commits {CHERRY_PICK_SCOPE} onto current main (never merge the "
    "branch), resolve conflicts against the spec, re-gate, then finish the notes at their roots.")
UNLANDED_RULE = shared_rule(
    f"For each {' or '.join(CARRIED_CLASSES)} branch named above, cherry-pick its unlanded commits {CHERRY_PICK_SCOPE} "
    "onto current main (never merge the branch) and re-gate before new work.")
LANDED_RULE = shared_rule(
    "For each LANDED branch named above, its landed part is already on main, so orient from the report only.")
HALF_RULE = shared_rule(
    "For each `status: half` note, read its record of the landed half and its kb/Work history before touching code, and "
    "finish the open half at its root.")
#: How a finisher answers a branch review's findings (kb/Work PB3027): once per spec however many reviewed branches its
#: pred names (PB4419, which found it first: two FINDINGS finishers of one file said it twice and the wave went RED).
FINDINGS_ANSWER = shared_rule(
    "Then answer EVERY finding of every branch review named in this spec by its id: fix it at its root (a regression "
    "test or golden with it) or answer `no_change_needed` with the reason, one line each in your report's "
    "`## Review findings` section; before you gate, run the targeted tests (P12's filter rules) over the tests that cover "
    "what each finding touched (MANDATORY-PRACTICES I12, kb/Work PB4888), then launch the gate as a FIX gate: "
    "`$env:COBOL_GATE_CLASS = 'fix'` in the PowerShell that starts `pwsh scripts/build-local.ps1 -Priority BelowNormal`; "
    "re-gate; your branch is reviewed again when it returns DONE (kb/Work PB3027).")
#: The --drain clause of a finisher group's pred (plan_wave.py --drain, the owner's: no new work); Group.close_pred adds it.
DRAIN_CLAUSE = shared_rule(
    "DRAIN (plan_wave.py --drain, the owner's: no new work, only in-process work to main): finish only what each branch "
    "named here STARTED and answer its review findings; a note its report says was NOT started stays open and "
    "unstarted: name it in your report.")


def join_preds(*preds: str) -> str:
    """Several preds as ONE instruction (Group.absorb, Group.close_pred): the facts of each in order, then every shared
    rule any of them carries, once, in declaration order; a sentence stated twice that no builder
    declared is stated once (once_rule.without_repeats)."""
    body = " ".join(p for p in preds if p)
    rules = [r for r in _SHARED if r in body]
    for r in rules:
        body = body.replace(r, "")
    return " ".join([without_repeats(body), *rules]).strip()


def replay_clause(replay: "Replay | None") -> str:
    """What a finisher is told when OTHER unlanded branches replay some of the branch's commits: take
    only the commits no outranking branch holds, because the branches that hold the rest are planned from and land them,
    and a second copy would land twice. Empty when nothing is replayed."""
    if not replay or not replay.by:
        return ""
    held = ", ".join(f"{b} ({n})" for b, n in replay.by)
    return (f" {len(replay.fresh)} of its commits are in no other branch ({', '.join(c[:9] for c in replay.fresh)}): "
            f"cherry-pick ONLY those; the others are replayed on {held} (patch-equivalent commits), which carry them to "
            f"main, and picking them again would land them twice.")


def half_clause(ids: list[str]) -> str:
    """What a finisher of `status: half` notes is told: which they are, and the HALF_RULE (the one text of the half arm
    and of a branch's resume instruction, plan_wave.py)."""
    return f"{', '.join(ids)} {'is' if len(ids) == 1 else 'are'} `status: half`. {HALF_RULE}"


def branch_resume(branch: str, nid_list: list[str], replay: "Replay | None" = None) -> str:
    return (f"Branch {branch} carries unlanded work for {', '.join(nid_list)} with no report."
            + replay_clause(replay) + " " + RESUME_RULE)


def finisher_pred(rep: Report | None, branch: str | None, cls: str, nid_list: list[str],
                  carried_by: str | None = None, replay: "Replay | None" = None) -> str:
    if rep is None:
        return FINISH_FIRST + branch_resume(branch or "?", nid_list, replay)
    if rep.finished and rep.review and rep.review.verdict == "FINDINGS":
        return (f"{FINISH_FIRST}the branch review of {rep.slug} ({rep.lead}) found {rep.review.findings} finding(s) at "
                f"head {rep.review.sha}: the records of kind `finding` in {rep.review.file} "
                f"(`python scripts/orchestrator/review_findings.py show {rep.review.file}`). Its branch {rep.branch} "
                f"(worktree {rep.worktree or 'removed'}) is {cls}: `git merge {rep.branch}` into your branch"
                + (f" (it is also contained in {carried_by}, whose report does not answer these findings and which may "
                   f"land its commits first: merge {rep.branch} only, never {carried_by}; kb/Work PB3150)"
                   if carried_by else "")
                + f", and read {rep.path} and its \"For the next implementer\" section. " + FINDINGS_ANSWER)
    where = (f"Its branch {rep.branch} (worktree {rep.worktree or 'removed'}, head {rep.head or '?'}) is {cls}. "
             + (f"It is contained in {carried_by}, which carries its work to main: `git merge {carried_by}` into your "
                f"branch (never cherry-pick {rep.branch}: its commits would land twice) and re-gate before new work."
                if carried_by else
                f"{replay_clause(replay).strip()} {UNLANDED_RULE}".strip()
                if cls in CARRIED_CLASSES else
                LANDED_RULE))
    return (f"{FINISH_FIRST}predecessor {rep.slug} ({rep.lead}) returned {rep.status or 'an unfinished report'} for "
            f"{', '.join(nid_list)}. Read {rep.path} first, its NEXT and its \"For the next implementer\" section, and "
            f"run `python tools/claude-skills/skills/agent-fleet/references/status_delta.py <its worktree>` when the "
            f"worktree still exists. {where}")


def title_of(g: Group) -> str:
    stem = pathlib.Path(g.file).name.split(".")[0] if g.file else ""
    words = re.sub(r"(?<=[a-z0-9])(?=[A-Z])", " ", stem).upper() if stem else "NOTES WITHOUT A COMMON FILE"
    return ("FINISH: " if g.kind == "finisher" else "") + words


#: The heading of the section of a CAMPAIGN LEAD note that holds the requirements every group of the campaign must meet
#:: the owner's standing instructions for the campaign, one bullet each. A prose section, not a
#: frontmatter list: a requirement is a sentence with commas, which the frontmatter list grammar (work._split_list,
#: with its C# parity twin) splits on.
REQUIREMENTS_HEADING = "## Standing requirements"


def campaign_requirements(note_text: str) -> list[str]:
    """The requirements a campaign lead note's REQUIREMENTS_HEADING section holds: its `- ` bullets, a bullet wrapped
    over several lines read as one sentence with its whitespace collapsed, in the order written. [] when the note has
    no such section. The section ends at the next heading."""
    out: list[str] = []
    inside = False
    for line in note_text.replace("\r\n", "\n").split("\n"):
        if line.startswith("#"):
            inside = line.strip() == REQUIREMENTS_HEADING
            continue
        if not inside:
            continue
        if line.startswith("- "):
            out.append(line[2:].strip())
        elif line.strip() and out and line.startswith(" "):
            out[-1] += " " + line.strip()
    return [" ".join(r.split()) for r in out]


def requirements_text(campaign: str, requirements: Sequence[str]) -> str:
    """One campaign's requirements as a group's spec body states them: ONE OWNER REQUIREMENTS lead-in for the campaign,
    then each requirement numbered and carried verbatim, which is what check_practices.py looks for in every rendered
    spec. The lead-in is stated once per campaign, never once per requirement: a spec says each rule once
    (once_rule.repeated_sentences, kb/Work PB3777), and a fixed prefix repeated before every one of a campaign's
    requirements is the same sentence twice (review R1-1 of wave 20261709). The lead-in names its campaign in each of
    its clauses, because the once-check splits at `;` and `:`: a clause that did not would repeat across two campaigns."""
    if not requirements:
        return ""
    return (f" ⛔ OWNER REQUIREMENTS (campaign {campaign}, standing; the branch reviewer raises a finding when your "
            f"branch lacks one of campaign {campaign}'s): " + " ".join(f"({i}) {r}" for i, r in enumerate(requirements, 1)))


def group_requirements(groups: Sequence[Group], cluster_of: Mapping[str, Any], notes_dir: pathlib.Path,
                       always: Sequence[str] = ()) -> list[dict[str, list[str]]]:
    """The standing requirements each group must meet, aligned with `groups`: `{campaign lead: requirements}`, {} for a
    group no campaign binds (kb/Work PB3359, review R1-1). Keyed to MEMBERSHIP, never to the planning mode: a group is
    bound by every campaign its notes' `cluster:` lists name (`cluster_of`: note id -> that list), so a fix-lane wave
    that plans a campaign member, or the finisher of a campaign branch, carries the requirement exactly as a
    `--cluster` wave does. `always` names campaigns that bind every group (the one a `--cluster` wave runs). A lead
    whose note has no REQUIREMENTS_HEADING section binds nothing."""
    read: dict[str, list[str]] = {}

    def of(lead: str) -> list[str]:
        if lead not in read:
            text = work.note_text(lead, notes_dir)  # the note AND its addenda: an owner addition is an addendum file
            read[lead] = campaign_requirements(text) if text is not None else []
        return read[lead]

    out = []
    for g in groups:
        leads = list(always)
        for nid in g.notes:
            cl = cluster_of.get(nid)
            leads += [c for c in cl if c not in leads] if isinstance(cl, list) else []
        out.append({lead: reqs for lead in dict.fromkeys(leads) if (reqs := of(lead))})
    return out


def unpartitioned(g: Group) -> str:
    """The plan table's and the spec's naming of a group whose set is EMPTY: no silence, and
    no hold either way."""
    return ("⚠ UNPARTITIONED (kb/Work PB3263, PB3670): no note of this group declares a file the partition covers (a "
            "site block's path under a campaign root) and no primary file was located, so it holds nothing and nothing "
            "holds it: it runs beside every other group, and from its first edit its worktree's actual diff is in "
            "flight like any other.")


def sites_text(g: Group, limit: int = 8) -> str:
    """The group's sites as its spec names them: each file, with the members its notes claim there in parentheses (keep
    your edits inside them: another group may hold the file's other members, kb/Work PB3670)."""
    return ", ".join(f + (f" ({', '.join(g.members[f][:8])})" if f in g.members else "")
                     for f in g.files[:limit]) if g.files else "see the notes"


def body_of(g: Group, notes: dict[str, Note], requirements: Mapping[str, Sequence[str]] = {}) -> str:
    parts = []
    for nid in g.notes:
        n = notes[nid]
        title = re.sub(rf"^{nid}\s*[—-]\s*", "", n.title)[:220]
        parts.append(f"{nid} ({len(n.rows)} inventory rows claimed): {title}")
    sites = sites_text(g)
    tail = ("Re-probe each note on your build, fix each at its root, sweep the sibling arms, and write closes_rows for "
            "every row the landing really closes.")
    if g.model == "opus" and g.why_model != "default":
        tail += f" Routed to Opus: {g.why_model}; settle any open design question against its design doc first."
    if not g.files:
        tail += (f" {unpartitioned(g)} In your first checkpoint, give each note a `**Sites:**` paragraph naming the "
                 "files it changes and the members it changes in them (`path` (`Member`, ...)), so later plans "
                 "partition on them.")
    # A declared set is a PREDICTION (kb/Work PB3640: PB3628's block named land_lane.py and its change also rewrote
    # prune_worktrees.lifecycle, beside PB3275): the note's block must end the change naming what the change changed.
    tail += (" SITES FOLLOW THE DIFF (kb/Work PB3640): when your diff changes a code file, or a member in one, that "
             "no note's `**Sites:**` paragraph names, add it to the paragraph of the note it serves in the same "
             "change, so a successor, a finisher and the next plan partition on what you really changed.")
    if g.overflow:
        tail += (f" ⛔ OVERFLOW CHAIN (one step per file, kb/Work PB4396): {', '.join(g.overflow)} share these files "
                 f"but do not fit one implementer's turns with these notes; a later wave plans them ONTO your branch, "
                 f"and the chain lands ONCE, with its last link (the branch survey holds yours IN FLIGHT until then, "
                 f"even reviewed CLEAN). Write your report's \"For the next implementer\" section for that link.")
    if g.blocked_by:
        tail += (f" ⛔ DEPENDENCY SUCCESSOR (blocked_by, kb/Work PB2120): these notes are blocked by "
                 f"{', '.join(g.blocked_by)}, which group {g.after}'s chain does in this wave. Build on that work, never "
                 f"around it: merge the predecessor branch the wave names before touching code, and if it did not "
                 f"finish its blocker, stop and return BLOCKED naming it.")
    return ("NOTES: " + " · ".join(parts) + f" CODE SITES the notes name: {sites}. {tail}"
            + "".join(requirements_text(lead, reqs) for lead, reqs in requirements.items()))


def as_group_json(g: Group, wave: str, notes: dict[str, Note], codes: str,
                  requirements: Mapping[str, Sequence[str]] = {}) -> dict[str, Any]:
    lead = max(g.notes, key=lambda i: (len(notes[i].rows), -g.notes.index(i)))
    out = {"letter": g.letter, "model": g.model, "slug": f"w{wave}{g.letter.lower()}", "group": title_of(g),
           "notes": ", ".join(g.notes), "lead": lead, "codes": codes,
           "root": (g.file + (" (also " + ", ".join(f for f in g.files if f != g.file)[:300] + ")"
                              if len(g.files) > 1 else "")) if g.file else "the files the notes name",
           "files": ", ".join(f"`kb/Work/{i}.md`" for i in g.notes), "body": body_of(g, notes, requirements),
           # the standing requirements of the campaigns this group's notes belong to: {campaign lead: [requirement]}
           "requirements": {k: list(v) for k, v in requirements.items()},
           # the group's file set as a LIST, which make_dispatch_specs.py records in the dispatch ledger,
           # and the members it claims in them, {file: [names]} (a file absent is claimed whole; kb/Work PB3670)
           "file_set": sorted(g.files), "member_set": g.claim.member_lists()}
    if g.pred:
        out["pred"] = g.pred
    if g.after:
        out["after"] = g.after
    # the chain's two records (kb/Work PB4396), which make_dispatch_specs.py writes into the dispatch ledger for the
    # branch survey (prune_worktrees.chain_links): the branches this group continues, which land with it, and the notes
    # a later link takes onto its branch, while which its branch does not land
    if g.continues:
        out["continues"] = list(g.continues)
    if g.overflow:
        out["overflow"] = list(g.overflow)
    return out
