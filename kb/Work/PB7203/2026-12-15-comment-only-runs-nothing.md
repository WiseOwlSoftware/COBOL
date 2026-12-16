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

**The C# half: reached by moving code rules to analyzers (coordinator decision, 2026-12-15).** The owner asked: "Why
should any C# test read the C# source code?" None should. A C# test that reads a product `.cs` to enforce a code rule
(the coordinator counts about 219 drift tests that grep product sources) is the wrong tool for the rule: a Roslyn analyzer
(`src/WiseOwl.Cobol.Analyzers` holds five) or a banned-symbol list checks the syntax and the semantics at compile time
and never sees a comment. So the C# half of the comment rule is reached by moving those code-rule drift tests to
analyzers, a subject the coordinator files on its own. Once no C# test reads a product source as data, a `.cs` input
keys by its comment-free form (the token stream: comments and layout dropped, every literal kept) with no exception
left to carve out. Checks whose subject IS comments, such as citation inventories, stay audits over the changed files.

**Rejected: splitting each test target into a source-reading family keyed by bytes and a code family keyed by the
token stream.** It was decided and then withdrawn the same day, before anything of it landed on the branch. It is two
mechanisms where one suffices: an attribution of test classes to families on top of a key, kept sound by a static
reading of what each class reaches. A scratch measurement showed why it would be costly to keep sound: the scan's bare
repository-root reads and their hand judgments do not say whether they read a `.cs` (a judged root in
`tests/_shared/TypeReferenceWalk.cs` reads product sources for their first comment; one in
`Listing/ListingJsonSchemaDriftTests.cs` reads the XML documentation the build makes from `///` comments), so the split
would need a second, prose-free declaration of every such site. Moving the rules to analyzers removes the reads
instead.
