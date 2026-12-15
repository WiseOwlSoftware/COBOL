# PB7203: a comment-only change runs no tests (owner decision, 2026-12-15)

On 2026-12-15 the owner decided, relayed by the pipeline coordinator to the step-6 builder: **"a comment-only change need
not run any tests."** A malformed comment shows up at the next compile or run, and a well-formed one is harmless.

**The shape (DESIGN-pipeline.md 5.2).** One rule in the key, never a special case for a comment-only diff: a CODE input's
key is its comment- and whitespace-free form. The decision names the exceptions, which keep their bytes in the key: COBOL
sources and every file a test reads as DATA. The audits whose subject IS comments (comment history, citations, `cite.py`)
still run, and only over the changed files (the measurement addendum records which audits ran).

**Built on `pipeline-redesign-s6-keys` (`scripts/self_test_inputs.py`, CODE AND DATA):**
- A Python module that a traced self-test or audit read only as code is keyed by `Tree.code`. That is the digest of its
  `ast.parse` tree with docstrings removed (`_without_docstrings`), dumped without line and column attributes. The tracer
  marks such reads `M` (an import's loader, the interpreter's own main script) and `S` (the script a Python child runs).
  For a key, a docstring is a comment, as the decision says; a test that reads one through `__doc__` is not provided for.
- The file is read from the working tree and checked against the tree's blob id (`git_blob_id`), so a file edited after
  the tree was loaded keys by its bytes, never by content that no run saw.
- Keyed by bytes: a module also opened as data, a declared read, a module that does not parse, and the key code
  (`KEY_CODE`). A change to the key code runs uncarried and is compared (5.11).

**Not built: the C# half, and why.** The decision asked that a C# comment change carry Unit and Conformance, either by the
deterministic build's output assembly bytes or by a token-stream form of each `.cs`. Both stop at the decision's own data
exception. The BUILD TARGETS audit's scan (`buildgraph.reads_in` over each target's `assembly_sources`, measured at this
branch's head with `E:/Temp/claude/s/394423966553/scratchpad/cs_reads.py`) finds that every test target spells a read
covering every C# source under `src/`. Each test target covers all 1,430 of them: conformance, unit, repo-drift,
characterization and build-graph. Unit alone has 381 test files that read C# source as text, and RepoDrift reads every
test source as well. Each target is keyed whole (its floor), so any one of those tests makes every `.cs` under `src/` a
data read of the whole target, and a comment can change what such a test sees.

So a C# comment change carries only once the source-reading tests are their own family with a declared key, which is
5.2's "family by family" narrowing (a unit-test class). After that, the compile-only remainder keys a `.cs` by its
token stream: comments and trivia dropped, and string, verbatim, raw and interpolated literals kept. The one C# lexer,
`scripts/csharp_lexer.py`, already partitions those forms. Keying by assembly bytes does not fit the key's place: a
target's key is decided before the build, and on CI hosts from git objects alone. The token form, its drift case and the
key's use of it are owed with that narrowing. Until then, a C# comment change runs the targets that read `src/` as data,
which today is all of them.
