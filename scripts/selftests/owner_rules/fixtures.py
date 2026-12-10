"""The planted repository and table rows the owner-rules cases build: no case reads the real table."""
import selftest_cases

C = selftest_cases.subject(__file__)   # scripts/owner_rules.py

FILES = {
    "CLAUDE.md": "## The rules\n1. **First rule.**\n## Testing and landing\n**Prove your work**\n",
    "PROMPT.md": "## 2. What done means\n",
    C.PRACTICES: "| P1 | a practice |\n",
    "a.py": "def enforce():\n    pass\nNAME = 1\nclass K:\n    pass\n",
    "t.py": "def case_one():\n    pass\n",
    "b.py": "def other():\n    pass\n",
    "d/design.md": "text\n",
    ".claude/agents/r.md": "reviewer\n",
    "C.cs": "class Rule { void Run(int x) { } }\n",
}
KINDS = {"PB11": "decision", "PB12": "defect", "PB13": "analysis"}
TREE = C.Tree(FILES.get, KINDS.get)
REVIEWED = "| OJ01 | r | CLAUDE.md rule 1 | `.claude/agents/r.md` |"


def row(**over):
    """One enforced row; `over` replaces a column by name."""
    base = {"id": "OR01", "rule": "r", "source": "CLAUDE.md rule 1", "enforcer": "`a.py#enforce`", "test": "`t.py#case_one`",
            "also": ""}
    base.update(over)
    return "| " + " | ".join(base.values()) + " |"


def findings(*rows, judgment=REVIEWED):
    """The findings for a table of `rows` plus one judgment row, with the row floors at 1."""
    saved = C.MIN_ENFORCED, C.MIN_JUDGMENT
    C.MIN_ENFORCED, C.MIN_JUDGMENT = 1, 1
    try:
        return C.judge("\n".join([*rows, judgment]), TREE)
    finally:
        C.MIN_ENFORCED, C.MIN_JUDGMENT = saved


def only(found, needle):
    """Whether `found` is exactly one finding and it says `needle`."""
    return len(found) == 1 and needle in found[0]
