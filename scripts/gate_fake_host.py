"""gate_fake_host.py — A PLANTED MACHINE FOR THE GATE (docs/rearchitecture/DESIGN-orchestrator-loop.md section 16.2):
a `gate_host.Host` whose populations are small and whose test hosts write the trx and the log the real ones write, each case
planting one defect into them. An ordinary module, no case and no expectation: the gate's case files
(`scripts/selftests/gate/`) and `scripts/arch/perf_baseline.py`'s self-test both plant `gate.Gate` over it."""

from collections import Counter
import json
from pipeline.capacity import QueueAbandoned, Slot
from pipeline.keys import Store as KeyStore  # noqa: E402  — THE one store (DESIGN-pipeline.md 5.2)
from pipeline import git as git_door  # noqa: E402  — THE one door to git (its GitError)
from pathlib import Path
from test_population import GATED_ASSEMBLIES, PopulationError, synthetic_listing, synthetic_trx
import buildgraph  # noqa: E402  — THE targets, their keys and the one store of their passes (kb/Work PB5207)
import lane_classification  # noqa: E402  — THE classification of a change no test reads
import printer_lanes  # noqa: E402  — the printer lanes the fake host plants (kb/Work PB6855)
import settle  # noqa: E402  — the settlers' record (`settle.Settled`) the planted settle answers
import sys
import threading
import time

from gate_host import FIRST_CLASSES, Host, HostTools, ONLY_CASES
from gate_legs import TRUNCATION
from gate_watchdog import Window
from host_resources import GENUINE_TEXT, OBSERVED

#: ⛔ A HARNESS NON-OBSERVATION NO HOST-RESOURCE SIGNATURE TAKES (DESIGN-landing-pipeline.md section 3.1): the recorded starved-child text with both
#: attempts at 58 % busy, inside the 52 to 64 % that measured non-observations showed (DESIGN-landing-pipeline.md section 3.1), below the row's 90 %.
UNOBSERVED_TEXT = OBSERVED["starved-child"].replace("100 % busy", "58 % busy")


#: THE BOUND OF A PLANTED ORDER: the longest an arm waits for the event its order needs, one the gate's own progress
#: sets (`FakeHost._ordered`). A wait that reaches it means the order never came: the arm says so, never green late.
ORDER_WAIT_S = 60.0

#: THE PLANTED HUNG HOST: a process that blocks for ever and uses no CPU, the shape of a hung Unit host.
HANG_FOREVER = (sys.executable, "-c", "import threading; threading.Event().wait()")

#: The stacks the planted hung host's sample answers: the shape `dotnet-stack report` printed for a .NET process with a
#: test-assembly thread blocked in a wait, its frames renamed to a test of the Unit
#: assembly, called by xunit's invoker and blocked in the runtime's code.
PLANTED_STACKS = """Thread (0x3E290):
  [Native Frames]
  System.Private.CoreLib.il!System.Threading.Thread.Sleep(int32)
  System.Private.CoreLib.il!System.Threading.Thread.StartCallback(class System.Threading.Thread*)

Thread (0x38084):
  [Native Frames]
  System.Private.CoreLib.il!System.Threading.WaitHandle.WaitOne()
  WiseOwl.Cobol.Runtime!WiseOwl.Cobol.Runtime.Communication.MessagingPeer.Receive(class System.String)
  WiseOwl.Cobol.Tests.Unit!WiseOwl.Cobol.Tests.Shared.LiveProcess.ReadLine()
  WiseOwl.Cobol.Tests.Unit!WiseOwl.Cobol.Tests.Unit.MessagingPeerTests+<AReceive_GetsTheMessage>d__4.MoveNext()
  System.Private.CoreLib.il!System.Reflection.MethodBaseInvoker.InvokeWithNoArgs(class System.Object,value class System.Reflection.BindingFlags)
  xunit.execution.dotnet!Xunit.Sdk.TestInvoker`1+<>c__DisplayClass47_0.<InvokeTestMethodAsync>b__1()
"""

#: The stacks of a hung host on which no test holds a thread (an awaited test): the shape the preflight-Characterization
#: host of logs/train-lane-20261208T121621Z-gate1.log showed ("no test frame on its stacks (an awaited test holds no
#: thread)"). The arm `stacks-no-test` plants them.
NO_TEST_STACKS = """Thread (0x2A10):
  [Native Frames]
  System.Private.CoreLib.il!System.Threading.Monitor.Wait(class System.Object,int32)
  System.Private.CoreLib.il!System.Threading.Thread.StartCallback(class System.Threading.Thread*)
"""


def died_log(asm: str, stem: str, reported: int) -> str:
    """THE PLANTED DEATH OF A TEST HOST: the log the Unit host of logs/train-lane-20261129T182540Z-gate1.log left,
    vstest's abort line, its results file, the host's own `Passed!` line
    over the `reported` cases its trx holds, and `Test Run Aborted.`; the host exits 1."""
    dll = f"WiseOwl.Cobol.Tests.{asm}.dll"
    return (f"Test run for tests\\WiseOwl.Cobol.Tests.{asm}\\bin\\Debug\\net11.0\\{dll} (.NETCoreApp,Version=v11.0)\n"
            "A total of 1 test files matched the specified pattern.\n"
            "The active test run was aborted. Reason: Test host process crashed : Process path: "
            f"tests\\WiseOwl.Cobol.Tests.{asm}\\bin\\Debug\\net11.0\\testhost.exe\n"
            f"Results File: {stem}.trx\n\n"
            f"Passed!  - Failed:     0, Passed: {reported:5}, Skipped:     0, Total: {reported:5}, Duration: 11 m 3 s - "
            f"{dll} (net11.0)\nTest Run Aborted.\n")


class FakeHost(Host):
    """A planted machine: a small population per assembly, and test hosts that write the trx and the log the real ones
    write — each arm plants one defect into them."""

    POPULATION = {
        "Conformance": ["N.Conf.A", "N.Conf.B", "N.Conf.C", "N.Conf.D", "N.Conf.E", "N.Conf.F"],
        "Unit": ["N.Unit.A", "N.Unit.B", "N.Unit.C", "N.Unit.D"],
        "RepoDrift": ["N.Drift.A", "N.Drift.B", "N.Drift.C"],
        "Characterization": ["N.Char.A", "N.Char.B"],
        "BuildGraph": ["N.Build.A"],
    }

    def __init__(self, root: Path, lock: Path, plant: set[str] = frozenset(),
                 trees: list[str | None] | None = None, base: str = "0" * 40, keys: dict[str, object] | None = None,
                 tools: str = "dotnet-sdk 10.0.403, python 3.15.2", store_dir: Path | None = None,
                 platform: str = "windows", graph: buildgraph.Graph | None = None, repo: Path | None = None,
                 preflight: dict[str, tuple[str, ...]] | None = None, failures: dict[str, dict[str, str]] | None = None):
        """`trees`: the working tree the gate measures, call by call (its start, then its end; the last value
        repeats); `base`: the planted cut point; `keys`: each planted tree's inputs (`target_keys`, kb/Work PB5218): a
        string stands for every target (two trees with one string differ only in paths no target reads), a dict names it
        per assembly (an assembly it does not name is the tree's own); a tree not named is its own for every target;
        `tools` and `platform`: the toolchain and platform the host reports; `store_dir`: the store (default: one per
        planted worktree; two hosts handed one directory are two worktrees of one repository). `graph` and `repo`: a
        planted graph over a REAL scratch repository (kb/Work PB5231): the generated targets really run, traced, and the
        keys are the real ones (`Host.generate`, `Host.target_keys`); `trees` then names that repository's real trees.
        Without them the graph is the real targets file, nothing is generated and the keys are planted. `preflight`: the
        planted preflight, each assembly's declared classes; by default the planted Characterization
        whole, as the real targets file declares it (`PREFLIGHT`). `failures`: per assembly, the cases that fail in
        whichever of its hosts runs them, each with its failure's text (a recorded run's, `test_population.failed_texts`
        of its trx); a case named and not run fails nowhere."""
        super().__init__(root)
        self.planted_graph = graph
        if repo is not None:
            self.repo = repo
        self.root, self._lock, self.plant, self.keys, self.tools = root, lock, set(plant), dict(keys or {}), tools
        self.store_dir, self.platform_name = store_dir or root / "store", platform
        self.trees, self.base_sha = list(trees or ["tree-1"]), base
        self.planted_preflight = dict(self.PREFLIGHT if preflight is None else preflight)
        self.sampling = 0.0   # the sampling rate (`sample_rate`)
        self.changes: dict[tuple[str, str], tuple[str, ...]] = {}   # (tree, tree) -> the paths between (`changed_paths`)
        self.failures = {a: dict(cs) for a, cs in (failures or {}).items()}
        #: Every host the gate started, in order, by its file name (`<assembly>` or `preflight-<assembly>`), and the
        #: cases each ran (a case runs once).
        self.hosts_run: list[str] = []
        #: The hosts started while the exclusive stage held every slot (`widen_slot` .. `narrow_slot`).
        self.hosts_widened: list[str] = []
        self.widened = False
        self.cases_run: list[str] = []
        self.committed_tree = self.trees[0]  # HEAD's tree: a gate of a clean working tree measures it
        self.slots_taken = 0
        self.suite_seen = None   # what the suite lane handed `suite_cases`: the generated outputs, by variable
        self.audited = self.built = self.toolchain_checked = False
        self.tooling_seen: bool | None = None   # what `audits` was told about the change
        self.change_seen: tuple[str, str] | None = None   # the (base, measured tree) `audits` was handed (kb/Work PB5225)
        self.only_seen: tuple[str, ...] | None = None   # the audits `audits` was handed by name (`only`), None for all
        self.at_once_seen = False   # whether `audits` was handed a red self-test's callback (`at_once`)
        #: Set when the gate stops the hosts for a RED audit; and when a test host starts (the "audit-late" arm's order).
        self.stopped_by_audit, self.host_started = threading.Event(), threading.Event()
        #: Set when every population host the gate starts has returned (`population_hosts`): the "audit-after-hosts"
        #: arm's audit turns RED only then.
        self.hosts_done, self._hosts_returned, self._population_returned = threading.Event(), 0, 0
        #: Set by the "slow-host" arm's console once the gate has written a heartbeat line: its planted
        #: hosts stay in their test phase until then.
        self.beat_seen = threading.Event()
        self.reflog: list[tuple[str, int]] = [("head-1", 0)]   # `head_reflog`: (commit, Unix time HEAD moved to it)
        self.slot_taken = threading.Event()   # the "audit-slot" arm's ordering: the audit is red once the gate is queued
        #: The bound of every planted order's wait (`ORDER_WAIT_S`), and each arm whose wait reached it (`_ordered`).
        self.order_wait_s, self.orders_missed = ORDER_WAIT_S, []
        self.ticket_live = False              # the "audit-slot" arm: the gate's ticket is in the planted queue
        #: The order the MAIN thread drove the host in: fetch, slot, build. The audits run beside it, in a thread of their
        #: own, so they are `audited`, never an event of this order.
        self.events: list[str] = []
        self.envs: dict[str, dict[str, str]] = {}
        self.listing_handed: dict[str, dict[str, str]] = {}   # what each listing was handed (`listing`, kb/Work PB5231)
        self.planted_peak: int | None = 7 << 30   # the slot-held tree's peak commit the host reports
        #: THE PLANTED SETTLE (`settle`): the settlers each call was handed; set once its planted settler runs; HEAD's
        #: commit (`head`), which its planted commit moves; the (base, measured tree) of every `audits` call; and HEAD's
        #: commit at each tracked-file listing (`tracked_files`), so a case sees which head the list is of.
        self.settled_by: list[list[str]] = []
        self.settle_started = threading.Event()
        self.head_commit = "head-1"
        self.audits_seen: list[tuple[str, str]] = []
        self.listed_at: list[str] = []
        self.growth: list[tuple[str, float, int]] = []   # the growth samples taken: (run name, tests_s, Conformance cases)
        #: the differential samples taken: (run name, harness key, a set stood, carried, carriable)
        self.carried: list[tuple[str, str, bool, int, int]] = []
        #: THE PROGRAM DIFFERENTIAL'S PLANTED WORLD, when the arm plants `differential`: the suite's
        #: manifest, the measured tree's entries (path -> blob) and the capture's rows (oracle id -> three digests); the
        #: Conformance population is then the suite's display names (`DIFFERENTIAL_POPULATION`).
        self.suite_manifest: dict = {}
        self.blobs: dict[str, str] = {}
        self.oracle: dict[str, tuple[str, str, str]] = {}
        self.captures = 0
        self.compiled: list[str] = []
        self.run_facts_text = "runtimes Microsoft.NETCore.App 10.0.4"   # what `run_facts` reports
        self.present: set[str] = set()   # the portable paths `portable_exists` finds
        if "differential" in plant:
            self.POPULATION = {**self.POPULATION, "Conformance": list(self.DIFFERENTIAL_POPULATION)}

    #: The planted suite's display names: four accept tests and one refusal of the carried families, and one case of no
    #: carried family, which always runs.
    DIFFERENTIAL_POPULATION = (
        *(f'WiseOwl.Cobol.Tests.Conformance.ConformanceSuiteTests_P{i}.SuiteTest_IsNoWorseThanItsVerdictAllows'
          f'(edition: "2023", id: "t{i}")' for i in range(1, 5)),
        'WiseOwl.Cobol.Tests.Conformance.ConformanceSuiteTests_P0.WiseOwlRefusal_RefusesTheSourceWithItsDiagnostic'
        '(id: "r5", edition: "2023")',
        "N.Conf.Hand",
    )

    def generate(self, tree, facets, stable):
        """The real generations over the planted graph's scratch repository (`graph`, kb/Work PB5231); none without one,
        once the graph has loaded (a malformed one raises here, as the real host's does). The `differential` arm plants
        the conformance suite as generated, its manifest `suite_manifest`."""
        self.graph()
        if "differential" in self.plant or "suite-lane" in self.plant:
            directory = self.root / "suite"
            (directory / "wiseowl").mkdir(parents=True, exist_ok=True)
            (directory / "wiseowl" / "manifest.json").write_text(json.dumps(self.suite_manifest),
                                                                 encoding="utf-8", newline="\n")
            return {"conformance-suite": buildgraph.Generation("conformance-suite", "k", "planted-suite", 1, directory,
                                                               False, None, "planted")}
        return super().generate(tree, facets, stable) if self.planted_graph is not None else {}

    def output_digest(self, generation):
        return generation.outputs if "differential" in self.plant else super().output_digest(generation)

    def run_facts(self) -> str:
        return self.run_facts_text

    def portable_exists(self, path: str) -> bool:
        return path in self.present

    def tree_entries(self, tree):
        """The planted measured tree (`blobs`), as `git ls-tree` entries."""
        return [(f"100644 blob {b}\t{p}".encode(), p) for p, b in sorted(self.blobs.items())]

    def oracle_digests(self, out, spawn, handed, only=None):
        """The planted capture (`oracle`) of the ids `only` names (every one without it), written as the oracle host
        writes it; `compiled` records each id compiled; `capture-fails` plants a host that failed."""
        self.captures += 1
        if "capture-fails" in self.plant:
            raise OSError("planted: `WiseOwl.Cobol.ArchOracle digests` exited 4")
        ids = set(Path(only).read_text(encoding="utf-8").split()) if only is not None else set(self.oracle)
        self.compiled += sorted(ids & set(self.oracle))
        out.write_text("".join(f"{i}\tpop\t{c}\t{d}\t{p}\t{a}\n" for i, (c, d, p, a) in
                               ((i, (*v, "")[:4]) for i, v in sorted(self.oracle.items())) if i in ids),
                       encoding="utf-8", newline="\n")
        return out

    #: The planted preflight by default: the planted Characterization whole (its one class), as the real targets file
    #: declares the real one.
    PREFLIGHT = {"Characterization": ("N.Char",)}

    def preflight(self) -> dict[str, tuple[str, ...]]:
        return dict(self.planted_preflight)

    def lock_path(self) -> Path:
        return self._lock

    def record_growth(self, run, tests_s, conformance):
        if "growth-unwritable" in self.plant:
            raise OSError("planted: the growth directory is read-only")
        self.growth.append((run.name, tests_s, conformance))

    def record_differential(self, run, harness, stands, carried, digested):
        self.carried.append((run.name, harness, stands, carried, digested))

    def toolchain(self) -> HostTools:
        """The planted host's tools: toolchain.env's, unless the arm plants `toolchain` (a JDK of another version) or
        `toolchain-unread` (a `dotnet --version` that did not answer within the probe's limit)."""
        self.toolchain_checked = True
        if "toolchain" in self.plant:
            return HostTools("toolchain", "jdk 23.0.2 (toolchain.env 27.0.1)")
        if "toolchain-unread" in self.plant:
            return HostTools("toolchain-unread", "dotnet-sdk did not answer within 60 s (toolchain.env 10.0.403)")
        return HostTools(None, self.tools)

    def fetch_bounce_results(self) -> str:
        return "build-local: ci bounce: none (a planted host asks GitHub nothing)"

    def take_slot(self, label, say, abandon):
        self.events.append("slot")
        if "slot-settings" in self.plant:
            raise ValueError("planted: settings.json turned malformed while the gate queued")
        if "audit-slot" in self.plant:   # every slot is held: the gate queues, and the audit turns RED meanwhile
            self.slot_taken.set()   # the gate is in the queue
            self.ticket_live = True
            deadline = time.monotonic() + 60
            try:
                while not abandon():
                    if time.monotonic() > deadline:
                        raise AssertionError("planted: the queued gate never saw the RED audit (it would have waited on)")
                    time.sleep(0.01)
            finally:
                self.ticket_live = False   # `acquire` drops the ticket on any exit
            raise QueueAbandoned("planted")
        self.slots_taken += 1
        return Slot(0, 1, 1, 0.0, -1)  # a held slot's shape, no lock: the cap itself is capacity.py's self-test

    def tracked_files(self, run):
        """The planted tracked-file list: two paths, NUL-separated, as `git ls-files -z` writes them."""
        self.listed_at.append(self.head_commit)
        path = run / "tracked-files.z"
        path.write_bytes(b"a.txt\0src/b.cs\0")
        return path

    def widen_slot(self, slot, say):
        """The exclusive stage's hold, planted: recorded in `events` (the cap and the queue are capacity.py's self-test)."""
        self.events.append("widen")
        self.widened = True
        say("gate-slot: planted: the exclusive stage holds every slot")

    def narrow_slot(self, slot):
        self.events.append("narrow")
        self.widened = False

    def default_base(self) -> str:
        return self.base_sha

    def lane(self, base, tree):
        """The planted lane: `inert` plants a change no test reads, `tooling-lane` one no compiler test reads; the
        classification itself is scripts/selftests/inert_lane/'s."""
        if "inert" in self.plant:
            return lane_classification.Lane("inert", "planted: all 2 changed path(s) are inert", tooling=False, reads_tooling=False)
        if "tooling-lane" in self.plant:
            return lane_classification.Lane("tooling", "planted: 1 of 1 changed path(s) are tooling no compiler test reads", tooling=True,
                                   reads_tooling=True)
        if "suite-lane" in self.plant:
            return lane_classification.Lane("suite", "planted: 1 of 1 changed path(s) add conformance cases", tooling=False,
                                            reads_tooling=False)
        return lane_classification.Lane("full", "planted: the full lane", tooling="tooling" in self.plant,
                               reads_tooling="tooling" in self.plant)

    def printer_lanes(self, base, tree):
        """The planted printer lanes: `printer-lane-red` plants a lane the gate cannot run (a family at its floor before its
        per-program run exists); otherwise the cecil lane is triggered and selects 0. The decision itself is
        scripts/printer_lanes.py's own self-test's."""
        if "printer-lane-red" in self.plant:
            return printer_lanes.Decision(texts=["cecil lane: NOT RUN (planted)"], red="planted: a family reached the cecil lane's floor")
        return printer_lanes.Decision(texts=["cecil lane: 0 admitted under cecil (planted)"], admitted={"cecil": 0})

    def platform(self) -> str:
        return self.platform_name

    def store(self) -> KeyStore:
        return KeyStore(self.store_dir)

    def sample_rate(self) -> float:
        """The planted rate (`sampling`): 0 by default, so an arm's carried cases are its own to name."""
        return self.sampling

    def changed_paths(self, a: str, b: str) -> tuple[str, ...]:
        """The planted paths between two planted trees (`changes[(a, b)]`); a pair not planted is one git cannot read."""
        try:
            return self.changes[(a, b)]
        except KeyError:
            raise git_door.GitError(f"no planted change between {a} and {b}") from None

    def graph(self) -> buildgraph.Graph:
        return self.planted_graph if self.planted_graph is not None else super().graph()

    def target_keys(self, tree, facets, outputs=None, refused=None):
        """The planted keys: per assembly, the tree's `keys` value (else the tree itself) with the facets; the real ones
        over a planted graph (`graph`). The real key's digest over a real tree is buildgraph.py's self-test and the
        real-key arm here."""
        if self.planted_graph is not None:
            return self._build_graph_passed(super().target_keys(tree, facets, outputs, refused))
        planted = self.keys.get(tree, tree)
        out = {}
        for asm in GATED_ASSEMBLIES:
            value = planted.get(asm, tree) if isinstance(planted, dict) else planted
            if asm in self.graph().exclusive() and "build-graph" not in self.plant:
                value = "build-files"   # no planted change touches a build file
            out[asm] = f"{asm}:{value}|{facets['platform']}|{facets['configuration']}|{facets['toolchain']}"
        return self._build_graph_passed(out)

    def _build_graph_passed(self, keys: dict) -> dict:
        """THE EXCLUSIVE STAGE'S TARGETS ARE UP TO DATE unless the arm plants `build-graph` (DESIGN-landing-pipeline.md section 3.2): their key
        is the build files, which no other planted change touches, so the store holds their pass at it, as a host's
        store holds one from the last change that touched a build file."""
        store = self.store()
        for asm in self.exclusive_passed():
            name, k = self.graph().by_assembly()[asm].name, keys.get(asm)
            if k and store.target_record(name, k) is None:
                store.record_target(name, k, {"assembly": asm, "run": "planted", "worktree": "planted",
                                       "counts": {"ran": len(self.POPULATION[asm])}})
        return keys

    def head(self) -> str | None:
        return self.head_commit

    def head_reflog(self):
        """The planted reflog (`reflog`, newest first): HEAD came to head-1 long before any run, unless an arm plants a move."""
        return list(self.reflog)

    def head_tree(self) -> str | None:
        return self.committed_tree

    def measured_tree(self) -> str | None:
        return self.trees.pop(0) if len(self.trees) > 1 else self.trees[0]

    def audits(self, spawn, say, tooling, change, only=None, at_once=None) -> list[str]:
        self.audited, self.tooling_seen, self.change_seen, self.only_seen = True, tooling, change, only
        self.at_once_seen = at_once is not None
        self.audits_seen.append(change)
        say("PLANTED-AUDIT-OUTPUT")
        if "audit-settle" in self.plant and len(self.audits_seen) == 1:   # red once the settler runs: its commit waits
            return self._arm_red(self.settle_started, "audit-settle", "RENDERED VIEWS RED")
        if "audit-late" in self.plant:   # red only once a test host is running, so the hosts have to be STOPPED
            return self._arm_red(self.host_started, "audit-late", "RENDERED VIEWS RED")
        if "audit-slot" in self.plant:   # red only once the gate is queued for the slot: it must withdraw and build nothing
            return self._arm_red(self.slot_taken, "audit-slot", "RENDERED VIEWS RED")
        if "audit-after-hosts" in self.plant:   # a self-test that hangs past the last host: no host to stop
            return self._arm_red(self.hosts_done, "audit-after-hosts", "SELF-TESTS HANG")
        return ["RENDERED VIEWS RED"] if "audit" in self.plant else []

    def _ordered(self, event: threading.Event, arm: str) -> bool:
        """Wait for the order the `arm` plants: `event`, which the gate's own progress sets. False when the wait reached
        its bound (`order_wait_s`): the order never came, and `orders_missed` names the arm."""
        if event.wait(self.order_wait_s):
            return True
        self.orders_missed.append(arm)
        return False

    def _arm_red(self, event: threading.Event, arm: str, red: str) -> list[str]:
        """The arm's planted RED once its order came; else a RED that names the missed order, so a case that reads the
        arm's reason is RED, never green a bound later as if the order had held."""
        return [red] if self._ordered(event, arm) else [f"PLANTED ORDER NEVER CAME: {arm}"]

    def stop_hosts(self) -> int:
        n = super().stop_hosts()
        self.stopped_by_audit.set()
        return n

    def built_self_tests(self, spawn):
        self.events.append("post-build self-tests")
        if "post-build-crash" in self.plant:
            raise RuntimeError("planted: a defect in the post-build self-tests' runner")
        if "post-build" in self.plant:
            return ["POST-BUILD SELF-TESTS RED"], ["--- post-build self-tests (0.0s) ---", "PLANTED-POST-BUILD-RED"]
        return [], ["--- post-build self-tests (0.0s) ---"]

    def fetch_corpus(self, spawn, say) -> list[str]:
        missed = []
        if "audit" in self.plant:   # the real fetch takes longer than the audits: the red is known before the slot
            missed = [] if self._ordered(self.stopped_by_audit, "audit") else ["PLANTED ORDER NEVER CAME: audit"]
        self.events.append("fetch")
        return missed

    def suite_cases(self, base, tree, run, handed, spawn, say):
        """The planted suite lane's test: `suite-red` plants a changed case that fails; it records what it was handed."""
        self.events.append("suite")
        self.suite_seen = handed
        if "suite-red" in self.plant:
            return False, "the 1 case(s) of 1 changed case folder(s) ran as 4 Conformance suite row(s): 3 passed, 1 failed"
        return True, "the 1 case(s) of 1 changed case folder(s) ran as 4 Conformance suite row(s): 4 passed, 0 failed"

    def build(self, spawn) -> bool:
        self.built = True
        self.events.append("build")
        if "crash" in self.plant:
            raise RuntimeError("planted: a defect in the driver's own code")
        return "build" not in self.plant

    def settle(self, spawn, settlers, say, may_commit):
        """The planted settle (`Host.settle`): `settle` plants a settler that lowers its file, committed once `may_commit`
        lets it (HEAD moves to `settled-1`, HEAD's tree to the next planted tree); `settle-refused` a worktree no
        settler may commit in; `settle-failed` a settler that exits 1; otherwise the settlers change nothing."""
        self.settled_by.append([s.name for s in settlers])
        if "settle-refused" in self.plant:
            raise settle.SettleError("planted: the worktree has main checked out")
        if "settle-failed" in self.plant:
            out = settle.Settled(failed={s.name: "exit 1: planted" for s in settlers})
            say(out.line())
            return out
        out = settle.Settled(ran=[s.name for s in settlers])
        if "settle" in self.plant or "audit-settle" in self.plant:
            self.settle_started.set()
            if (why := may_commit()) is not None:
                out.failed["commit"] = why
            else:
                out.commit, self.head_commit, self.committed_tree = "settled-1", "settled-1", self.trees[0]
                self.reflog.insert(0, (out.commit, int(time.time())))
        say(out.line())
        return out

    def listing(self, asm, spawn, handed=None):
        self.listing_handed[asm] = dict(handed or {})
        if "population" in self.plant and asm == "Unit":
            raise PopulationError("Unit: planted: `--list-tests` exited 1 (a test class's static constructor threw)")
        path = synthetic_listing(self.root / f"src-listing-{asm}.txt", self.POPULATION[asm])
        text = Path(path).read_text(encoding="utf-8")
        return Counter(self.POPULATION[asm]), text

    def run_host(self, asm, run, env, spawn, name, say) -> int:
        self.envs[name] = dict(env)
        self.hosts_run.append(name)
        if self.widened:
            self.hosts_widened.append(name)
        if f"hang-{name}" in self.plant:   # a host that blocks for ever, judged by the REAL watchdog
            try:
                return self.watched(list(HANG_FOREVER), asm, run, env, spawn, name, say)
            finally:
                with self.hosts_live.lock:
                    self._hosts_returned += 1
                    if name == asm:
                        self._population_returned += 1
        if "audit-late" in self.plant:   # a host that runs until the gate stops it (Host.stop_hosts), writing nothing
            self.host_started.set()
            self._ordered(self.hosts_live.stopping, "audit-late")
            with self.hosts_live.lock:
                self.hosts_live.stopped.add(-1)   # what `_Live.stop_all` records for a real host it kills
            return 1
        try:
            return self._planted_host(asm, run, env, name)
        finally:
            with self.hosts_live.lock:
                self._hosts_returned += 1
                if name == asm:   # the population's hosts (a preflight host is none of them)
                    self._population_returned += 1
                if self._population_returned == len(self.population_hosts()):
                    self.hosts_done.set()

    def hang_window(self, asm):
        """A planted window of a second (the real one is HANG_FACTOR times the heaviest class's weight)."""
        return Window(1.0, "planted: 1 s")

    def watchdog_poll_s(self) -> float:
        return 0.1

    def sample_stacks(self, pids, out):
        """The stacks a real `dotnet-stack report` took of a .NET process blocked in a test (PLANTED_STACKS), or with no
        test on any thread (NO_TEST_STACKS, the arm `stacks-no-test`)."""
        stacks = NO_TEST_STACKS if "stacks-no-test" in self.plant else PLANTED_STACKS
        out.write_text(stacks, encoding="utf-8", newline="\n")
        return stacks, ""

    def exclusive_passed(self) -> tuple[str, ...]:
        """The exclusive stage's targets the store holds a pass for at their key (`_build_graph_passed`): every one,
        unless the arm plants `build-graph`. A gate starts no host for them."""
        return () if "build-graph" in self.plant else self.graph().exclusive()

    def population_hosts(self) -> list[str]:
        """The assemblies whose population host a gate in a fresh directory starts: every gated one but those
        `exclusive_passed` names and those the planted preflight runs whole (`planted_preflight_whole`). The
        "audit-after-hosts" arm's order is that each of them has returned (`hosts_done`)."""
        skip = set(self.exclusive_passed()) | set(self.planted_preflight_whole())
        return sorted(a for a in GATED_ASSEMBLIES if a not in skip)

    def planted_preflight_whole(self) -> list[str]:
        """The assemblies the planted preflight runs whole (every planted case is of a declared class): their population
        host never starts."""
        return [a for a, cs in self.planted_preflight.items()
                if all(any(n.startswith(c + ".") for c in cs) for n in self.POPULATION[a])]

    def peak_commit(self) -> int | None:
        return self.planted_peak

    def _exhaustion(self, asm: str) -> dict[str, str]:
        """The failed cases a host-resource arm plants, by name: their texts as a real run
        recorded them (host_resources.OBSERVED)."""
        conf, unit = self.POPULATION["Conformance"], self.POPULATION["Unit"]
        for tag in OBSERVED:
            if f"exhausted-{tag}" in self.plant and asm == "Conformance":
                return {conf[0]: OBSERVED[tag], conf[1]: OBSERVED["empty-output"]}
        if "starved-alone" in self.plant and asm == "RepoDrift":   # a non-observation, nothing beside it
            return {self.POPULATION["RepoDrift"][0]: OBSERVED["starved-child"]}
        if "unobserved" in self.plant and asm == "RepoDrift":   # a non-observation on a host with processors to spare
            return {self.POPULATION["RepoDrift"][0]: UNOBSERVED_TEXT}
        if "unobserved-mixed" in self.plant:   # the same beside a genuine red of another host
            return ({self.POPULATION["RepoDrift"][0]: UNOBSERVED_TEXT} if asm == "RepoDrift"
                    else {self.POPULATION["Unit"][0]: GENUINE_TEXT} if asm == "Unit" else {})
        if "empty-only" in self.plant and asm == "Conformance":
            return {conf[0]: OBSERVED["empty-output"], conf[1]: OBSERVED["silent-exit"]}
        if "exhausted-mixed" in self.plant:
            return ({conf[0]: OBSERVED["pagefile-quota"], conf[1]: OBSERVED["torn-decode"]} if asm == "Conformance"
                    else {unit[0]: GENUINE_TEXT} if asm == "Unit" else {})
        if "exhausted-nostart" in self.plant and asm == "Conformance":
            return {conf[0]: OBSERVED["empty-output"]}
        return {}

    def _planted_host(self, asm, run, env, stem) -> int:
        if "tamper-output" in self.plant:   # a host that writes into the generated output it was handed (kb/Work PB5231)
            for name, directory in env.items():
                if name.startswith("WISEOWL_COBOL_GATE_") and name not in (ONLY_CASES, FIRST_CLASSES):
                    for manifest in Path(directory).rglob("*.json"):
                        manifest.write_text("{}\n", encoding="utf-8", newline="\n")
        if "own-generation" in self.plant and asm == "Conformance":   # a host that ignored the hand-off
            with open(env["WISEOWL_COBOL_HARNESS_LOG"], "a", encoding="utf-8", newline="\n") as log:
                log.write(f"2026-11-11T00:00:00Z\t1\t{buildgraph.OWN_GENERATION}  suite :: planted\n")
        if "slow-host" in self.plant:   # a host in its test phase, silent, until the gate's heartbeat line has been seen
            self._ordered(self.beat_seen, "slow-host")
        only = env.get(ONLY_CASES)   # a RETRY (kb/Work PB5099): the host runs exactly the cases its file names
        if "ignore-only" in self.plant and stem == asm:   # a population host that runs its whole assembly whatever it
            only = None                                   # is handed (the preflight's cases run twice)
        names = Path(only).read_text(encoding="utf-8").splitlines() if only else self.POPULATION[asm]
        stems = [n[:-len(TRUNCATION)] for n in names if n.endswith(TRUNCATION)]   # GateOnly.CasesOf's two forms
        cases = [(n, ["Passed"]) for n in self.POPULATION[asm] if n in names or any(n.startswith(s) for s in stems)]
        self.cases_run += [f"{asm}: {n}" for n, _ in cases]
        if f"died-{stem}" in self.plant:   # a host that DIES under its run (`died_log`): its last case is never reported
            synthetic_trx(run / f"{stem}.trx", cases[:-1])
            (run / f"{stem}.log").write_text(died_log(asm, stem, len(cases) - 1), encoding="utf-8", newline="\n")
            return 1
        red = (asm == "Conformance" and "red" in self.plant) or (
            stem != asm and "preflight-red" in self.plant and asm == "Characterization") or (
            stem != asm and "drift-red" in self.plant and asm == "RepoDrift")   # a red drift-stage case (DESIGN-landing-pipeline.md section 5.1)
        if red:
            cases[0] = (cases[0][0], ["Failed"])
        ran = {n for n, _ in cases}
        messages = self._exhaustion(asm) | {c: t for c, t in self.failures.get(asm, {}).items() if c in ran}   # failed cases whose texts are the host's, or a genuine one
        if "exhausted-nostart" in self.plant and asm == "Unit":   # a host that could not start: no trx, the host's error
            (run / f"{stem}.log").write_text("Failed to create CoreCLR, HRESULT: 0x8007000E\n", encoding="utf-8",
                                            newline="\n")
            return 1
        for i, name in enumerate(c for c, _ in cases):
            if name in messages:
                cases[i] = (name, ["Failed"])
        red = red or bool(messages)
        # THE PREFLIGHT HOST'S OWN FAILURES, planted on Characterization's:
        # a crash (no trx, no verdict line, exit 1), an exit 0 with no trx, an exit 0 with one case short in its trx, and a
        # red with every case Passed (a fixture's Dispose that throws: `preflight-cleanup-red`, below).
        planted_pre = {p for p in self.plant if p.startswith("preflight-")} if stem != asm and asm == "Characterization" else set()
        if "preflight-crash" in planted_pre:
            (run / f"{stem}.log").write_text("The active test run was aborted. Reason: Test host process crashed\n",
                                             encoding="utf-8", newline="\n")
            return 1
        if "preflight-no-trx" in planted_pre:
            (run / f"{stem}.log").write_text("", encoding="utf-8", newline="\n")
            return 0
        if "preflight-short" in planted_pre:
            cases = cases[:-1]
        if asm == "Conformance" and "drop" in self.plant:
            cases = cases[1:]
        if asm == "Conformance" and "duplicate" in self.plant:
            cases.append(("N.Conf.A", ["Passed"]))
        if asm == "Conformance" and "foreign" in self.plant:
            cases.append(("N.Conf.NeverListed", ["Passed"]))
        if asm == "Conformance" and "skip" in self.plant:
            cases[-1] = (cases[-1][0], ["NotExecuted"])
        if not (asm == "Unit" and "no-trx" in self.plant):
            synthetic_trx(run / f"{stem}.trx", cases, messages=messages)
        passed = sum(o == ["Passed"] for _, o in cases)
        failed = sum(o == ["Failed"] for _, o in cases)
        log = [f"  Failed {cases[0][0]} [1 s]", "  Error Message:", "   PLANTED-RED-MESSAGE"] if red else []
        if asm == "Conformance" and "log-miscount" in self.plant:   # a red the trx does not account for: the log counts one more
            failed += 1
        log.append(f"{'Failed!' if red else 'Passed!'}  - Failed:     {failed}, Passed:     {passed}, Skipped:     0, "
                   f"Total:     {len(cases)}, Duration: 1 s - WiseOwl.Cobol.Tests.{asm}.dll (net11.0)")
        (run / f"{stem}.log").write_text("\n".join(log) + "\n", encoding="utf-8", newline="\n")
        return 1 if red or (asm == "Conformance" and "cleanup-red" in self.plant) or "preflight-cleanup-red" in planted_pre \
            else 0   # cleanup-red: all Passed, exit 1
