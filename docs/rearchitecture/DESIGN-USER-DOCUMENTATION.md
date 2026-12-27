# DESIGN — User documentation, publication and distribution

> **Status:** design, owner decisions recorded in `kb/Work/R50.md` and `kb/Work/R70.md`. The work that implements this doc
> is tracked ONLY in `kb/Work/` — this doc never carries a worklist.

## §1 The obligation

ISO/IEC 1989:2023 §2023:4.2.16 (`cite.py --check 4.2.16` OK): *"An implementation shall satisfy the user documentation
requirements specified in 4.2.3, 4.2.4, 4.2.5, 4.2.6, 4.2.10, 4.2.12, and 4.2.13 by specification in at least one
form of documentation."* Any form qualifies — manuals, on-line documentation, help screens — and a requirement may be
met by reference to other documents.

| Clause | Subject | Current source of truth |
|---|---|---|
| §2023:4.2.3 | Interaction with non-COBOL runtime modules | .NET interop: `INTERPROGRAM_DESIGN.md`, R48 (STOP RUN under a .NET host) |
| §2023:4.2.4 | Interaction between COBOL implementations | not yet written as user text (migration chapter) |
| §2023:4.2.5 | Implementor-defined language elements | `docs/CONFORMANCE.md` §7 (Annex A.1 register, 182/182) + §3 determinations |
| §2023:4.2.6 | Processor-dependent language elements | `docs/CONFORMANCE.md` §2 (Annex A.3) + §4 documented non-support |
| §2023:4.2.10 | Nonstandard extensions | `docs/CONFORMANCE.md`, `GnuCOBOL extensions.md`, dialect gating |
| §2023:4.2.12 / §2023:4.2.13 | Archaic / obsolete elements | `constructs/` + `VERSION_CHANGE_REFERENCE.md` (edition matrix) |

The facts exist; what is missing is a USER-facing presentation, versioned with the compiler.

## §2 Decisions (R50, R70)

1. **Docs-as-code, not a wiki.** The §2023:4.2.16 documentation describes ONE compiler version, so it is versioned,
   reviewed and built with the code (the rustc book / Reference, CPython `Doc/`, GnuCOBOL's Texinfo manual,
   dotnet/docs all do this). A wiki is unversioned, unreviewed and cannot be generated.
2. **Astro Starlight**, hosted on **wiseowlsoftware.com** (the existing Astro site, which carries Demeanor's docs).
3. **The home page bifurcates** into two products; **Demeanor remains primary**.
4. **NuGet distribution under the `WiseOwl.` prefix**, as Demeanor ships (`WiseOwl.Demeanor`, `WiseOwl.Demeanor.MSBuild`).
5. **Seven parts, the language reference first** (R70): getting started and a tutorial, the programming guide, the
   language reference, the diagnostics reference, the runtime reference, conformance and editions, migrating (§4.1).
   The language reference is built first, 1985 first; the later editions annotate the same entries, so there is one
   book and never one per edition.
6. **The four spec transcriptions are published** as appendices, each with its acknowledgment paragraphs in full and
   first (R70; §4.3).
7. **Public now, as a preview** at `/cobol/docs/next/` (R70; §3).
8. **`cobol --explain <code>`** prints a diagnostic's page, and every diagnostic line carries its page's address (R70;
   §4.5).

## §3 Source layout and publication

**What a reader sees:** ordinary web pages at `https://www.wiseowlsoftware.com/cobol/docs/` — browse, search and link
like any documentation site, nothing to download or install. The preview of `main` is public at
`/cobol/docs/next/`, and every diagnostic links its page there. Once releases exist a version picker switches between
them, and `/cobol/docs/latest/` is the default. Everything below is BUILD plumbing that readers never see.

- **Source:** `docs/manual/` in THIS repo, Starlight-compatible Markdown (frontmatter `title`, `description`,
  `sidebar.order`). Hand-written pages live there. The language and diagnostics references (`docs/manual/reference/`)
  are committed pages that a generator writes and writers fill: the generator owns the regions fenced
  `<!-- generated:NAME -->` and rewrites them on every run, and the writer owns the regions fenced `<!-- hand:NAME -->`,
  which a generator seeds once and never touches again (`scripts/docs/ref_pages.py`, §4.2).
- **The standard appendices** (`docs/manual/standard/<edition>/`) are rendered from `specs/` by
  `scripts/docs/ref_standard.py --write` when the bundle is built, and are not committed (`.gitignore`): they are the
  transcriptions themselves, and a second committed copy of them would only drift.
- **Bundle (a build input, never a user download):** `scripts/docs/bundle.py` makes `docs-bundle-<version>.zip` (the
  pages, the rendered appendices and an `index.json` with version and commit), and the publishing workflow (§6) attaches it to the
  release. `main` has no bundle of its own: a rolling one would need a release that changes under its name, and the site
  makes `next` from a checkout of `main`.
- **Site:** the wiseowlsoftware.com repo mounts Starlight at `/cobol/docs/` and its build puts each release's bundle into
  `src/content/docs/cobol/<version>/`, beside `next`; `/cobol/docs/latest/` aliases the newest release. The site repo owns theme,
  navigation and the bifurcated home page; this repo owns the content. Neither copies the other's files by hand.
- **Why a bundle, not a submodule or a copy:** the site builds any number of versions without checking out old
  compiler trees, and the conformance statement a user reads is byte-for-byte the one that shipped with their version.

Every link between pages is relative and ends in a slash (`../editions/`), so a bundle mounted at any version prefix
keeps its links; no page links a file outside `docs/manual/`, and no page sends the reader to a path of the source
repository (`docs/…`, `tests/…`): the manual describes the installed product, whose user has no checkout. A page names the
document it means (the conformance statement) and, once the manual carries it, links that chapter.

## §4 Content map

### §4.1 The seven parts

| Part | Where | State |
|---|---|---|
| 1. Getting started and a tutorial | `install.md`, `getting-started.md` | hand-written; the tutorial is to come |
| 2. Programming guide | `user-guide/`, `dotnet-interop.md`, `separately-compiled-units.md` | hand-written (§4.6) |
| 3. Language reference | `reference/1985/` | generated frame, hand-written entries (§4.2) |
| 4. Diagnostics reference | `reference/diagnostics/` | generated frame, hand-written cause and example (§4.5) |
| 5. Runtime reference | file status, exception conditions, run-time errors, the `WISEOWL_COBOL_*` variables | to come (§4.4) |
| 6. Conformance and editions | the conformance statement, `reference/editions.md`, `reference/command-line.md`, `user-guide/editions.md` | §4.4 |
| 7. Migrating | `migrating.md` | hand-written (§4.6) |

The appendices of §4.3 are the standard's own text, which every part links.

### §4.2 The language reference

`scripts/docs/ref_language_85.py` writes one page per language element of ANSI X3.23-1985 and its Intrinsic Function
amendment, under `reference/1985/<group>/<element>/`: the groups are the language concepts, program structure, the four
divisions, the compiler-directing statements, COBOL words, the special registers and the intrinsic functions, and
within a group the pages are in alphabetical order. The elements come from the 1985 rule catalog
(`docs/rearchitecture/spec-rule-catalog-1985.json`) read against the transcription's clause structure: a clause whose
heading names a statement, clause, paragraph, entry, function or header is an element; the same element described by
several modules (OPEN in the Sequential, Relative, Indexed and Report Writer modules) is one page; and the concepts with
no general format of their own (conditional expressions, the glossary, the reference format) are topics the generator's
`TOPICS` table names. Every catalog rule is on exactly one page, and a rule that falls on none fails the generator.

A page has eight sections:

| Section | Owner | Content |
|---|---|---|
| Purpose | writer | what the element is for (seeded with a TODO) |
| Syntax | writer | seeded with the transcription's general format, marked as not yet checked against the printed page (its form: below) |
| Rules | writer | seeded with every catalog rule of the page (its id, its linked citation and its text); the writer rewrites them as prose and keeps every rule's id or citation |
| WiseOwl COBOL specifics | generated, then writer | the conformance statement's entries that cite the page's rules (and, separately, those that decide a point of the 2023 rules they became), and the rules documented as not supported |
| Editions | generated | what ISO/IEC 1989:2023 keeps, changes and removes of the page's rules, from the 1985 traceability inventory's change records |
| Examples | writer | programs in a `cobol edition=85 format=fixed` fenced block, each followed by the `text title="Output"` block of what it displays |
| Diagnostics | generated | the codes whose descriptors cite a rule of the page |
| Proven by | generated | the conformance-suite tests whose header names a rule of the page |

The 2002, 2014 and 2023 editions are added as annotations of the same entries (decision 5), each from its own rule
catalog and transcription. `docs/manual/reference/CONTRIBUTING.md` is the writers' brief.

**What the pages print, for the site to style.** The pages carry no inline styles; a few classes mark what the print
conventions of the standard say, and the site's stylesheet (`src/styles/cobol-docs.css`) owns how each looks. A general
format is a bare `<pre>` block (the transcription's `style="line-height:1"` is dropped: `ref_standard.published`). The marks:

| Class | Where | What it marks |
|---|---|---|
| `l2` | `<span>` around words, a list item, a heading or a table cell; around a boxed row of a general format | a specification unique to level 2 (the high level) of a 1985 module, which the standard prints in a box (§1985:IV.1 p1). The transcription draws the box as `║` at each end; `ref_standard.boxed` makes it the mark and drops the bars from running text |
| `l2b` | `<span>` around a `║` inside a general format | a bar of that box, kept as a character so the diagram's columns hold, drawn invisibly |
| `spec-page` | `<p>` (block) or `<span class="spec-page spec-inline">` (inside a sentence a page break cuts) | where a printed page begins, `p. VI-4 · page 236 · Nucleus - COBOL Source Program`: the page's folio, its page of the scanned PDF, its running header, with `id="page-236"` and the citation anchors of the page (`ref_standard.page_marker`) |
| `spec-folio-end` | `<p>` | a folio printed inside a page (pages of another scan the 1985 transcription stands in): `p. XIII-30 ends` |

A line of running text the 1985 standard boxes whole, a format's label or a note, also says so in words
(`<u>Format 3</u> (high level):`, `ref_language_85.syntax_text`, §1985:IV.1 p1). Each edition's index page carries a legend
of every mark its pages use (`ref_standard.legend`), written from the standard's own clauses (`LEGEND_CLAUSES`): the ISO
editions mark no level 2, obsolete or archaic element in the text (their Annex lists name them), so their legends show
the key-word underline, the brackets and the page break. A program's output block is titled (`text title="Output"`),
which Expressive Code prints over the block. An example's info string states its reference format (`format=fixed` or
`format=free`), which a site's code-block plugin reads (Expressive Code keeps the info string's `key=value` pairs as the
block's meta options) to draw the fixed-form column guide.

**The anchor scheme.** Every clause and every rule the citation grammar (`scripts/spec/citation.py`) can name has a
stable anchor, derived from its locator and designator: the text lowercased, each run of other characters one hyphen.
`§1985:VI.6.19` is `standard/1985/section-vi-6/#vi-6-19`; `§1985:VI.6.19.4 GR3` is `#vi-6-19-4-gr3`; a sub-item
anchors at its rule (`GR6d.2` at `#…-gr6`); a unit of unnumbered text keeps its unit (`p2`); a Format, Table or list
item anchors at its clause; Amendment 1's `§1989:A.2.5` is `standard/1985/amendment-1/#a-2-5`. `ref_standard.url`
is the one function that maps a citation to its address, and every generated link goes through it.

**What rendering changes.** Besides the page markers (the 1985 transcription's folio line, `## Page N` heading and running
header, which `rule_catalog_1985.furniture` reads, become one marker, and a page break inside a sentence or a list item
run-on stays inside it: `render_lines`, `listed`), the level 2 marks (`boxed`) and the links: a general format opens with a bare `<pre>`
(`published`); a list the transcription writes one item per line with no blank line between (`1\)`, `a.`, `(1)`), which
Markdown would run into one paragraph, is printed as an HTML ordered list of its numbering, each item's text a Markdown
paragraph that keeps its anchors and links (`listed`); and the two pages that open an edition carry a sidebar label
without the edition's name ("Preface and contents", "Front matter"), since the site lists them under a group that names
it.

### §4.4 Conformance, editions and the runtime reference

- *Conformance statement* (§2023:4.2.5, §2023:4.2.6, §2023:4.2.10) is one document, `docs/CONFORMANCE.md`, rendered
  from `docs/conformance/` and carried by every package. The manual points to it and holds no second copy.
- *Edition matrix* (§2023:4.2.12, §2023:4.2.13), `reference/editions.md`: per construct, the introducing edition, the
  removing edition, archaic or obsolete status and the diagnostic, written by `scripts/docs/ref_compiler.py` from
  `tests/version-matrix/constructs/`. The elements the catalogue lists and the compiler does not provide are named in the
  page's hand region.
- *Command-line reference*, `reference/command-line.md`: written by the same generator from the `cliOptionReference` fact,
  which `DocumentedFactsDriftTests` holds equal to the options and help texts of `cobol --help`; a hand region per option
  adds what the help text leaves to the manual.
- *Runtime reference* (to come): the file status values, the exception conditions, the run-time errors and the
  `WISEOWL_COBOL_*` variables, from the runtime's own tables; and the runtime API from its XML documentation comments.

### §4.5 The diagnostics reference and `cobol --explain`

`scripts/docs/ref_diagnostics.py` writes one page per diagnostic code, `reference/diagnostics/<code>/`, from
`tests/doc-facts/diagnostics/<CODE>.json`, which the Unit test `DiagnosticReferenceFactsTests` writes from the
compiler's descriptors (the diagnostic catalog, the parser's descriptors and the construct registry) and holds equal
to them. A page gives each descriptor of the code its severity, its warning suppression key, the rule it enforces
linked into the appendix, its 1985 rule and its message, then the writer's *Cause and fix* and *Example*. The
descriptor's maintainer prose (a sentence that names a register note or a compiler type) is left off the page.

`cobol --explain <code>` prints the page (`src/WiseOwl.Cobol.Cli/DiagnosticHelp.cs`). The pages are resources of the
CLI assembly, embedded from `docs/manual/reference/diagnostics/` at build time, so the command prints the page of the
build that reported the code, with no install path to probe and no network; a code with no page is a usage error,
exit status 64. Every diagnostic line the command prints ends with its page's address,
`https://www.wiseowlsoftware.com/cobol/docs/next/reference/diagnostics/<code>/` (`DiagnosticHelp.BaseUrl`, the one base).
The address is presentation: the CLI appends it to a line that is a diagnostic record's rendering, and the `Diagnostic`
record, the listing and every other reader of a diagnostic see the code and message alone.

### §4.6 Hand-written pages

- *Install* (`install.md`) — prerequisites, verifying the install and what a compile deploys. Until the packages of §6 are
  published it says that the compiler is not released yet, and gives no install command that does not work today. Its text for
  the first release stands beside today's in the same page (and so in `release-notes.md`):
  `python scripts/release/may_publish.py --write-first-release` switches the pages, and the publishing workflow refuses to publish
  while a page has not been switched.
- *Getting started* (`getting-started.md`) — hello world; compile, run, the produced assembly, reading a diagnostic.
- *User guide* (`user-guide/`, one page each) — `command-line.md`: the `cobol` command, options, `--explain`, output
  files, exit statuses; `editions.md`: `--std 85|2002|2014|2023`, `--permissive`, archaic/obsolete warnings,
  `--flag-extensions`; `source-format.md`: reference format (fixed / free / `>>SOURCE`), COPY libraries and search;
  `run-units.md`: run units and STOP RUN under a .NET host (R48); `locale-and-collation.md` (A.4.9); `exceptions.md`;
  `files.md`: the basics of file handling (the *File types* chapter below is the full account). `command-line.md` holds
  the concepts and links the generated command-line reference for the options.
- *File types* (owner decision) — the implementation and support of each file kind, per
  organization: sequential, line sequential, relative, indexed, sort-merge and report files. For each it gives the
  access modes and statements per edition, the on-disk format, the limits (DOC-A.1-107 and the other DOC-A.1 rows),
  foreign files ('39'), the Latin-1 no-CODE-SET rule of R47 and the status codes. It also covers sharing and record
  locking, APPLY COMMIT / COMMIT / ROLLBACK and the crash guarantee, the performance a user can plan by, and the SORT
  work files' memory limit and location.
- *.NET interoperability* (§2023:4.2.3, `dotnet-interop.md`) — calling COBOL from C#, what crosses the boundary, what a call
  throws, trimmed/AOT applications; and the statement that COBOL cannot call non-COBOL code (DOC-A.1-13, -15, -141).
  The "Separately compiled units and the repository" chapter is its own page (`separately-compiled-units.md`).
- *Migrating* (§2023:4.2.4, `migrating.md`) — from IBM Enterprise COBOL, Micro Focus and GnuCOBOL: what is standard, what is a
  dialect extension, what WiseOwl COBOL rejects and why; it carries the §2023:4.2.4 statement that no interaction with other
  COBOL implementations' runtime elements is supported.
- *Release notes* (`release-notes.md`) — per version, derived from the DEVLOG entries between release tags (edited, not
  dumped); the page states the convention until a release exists.

Every behavioral statement on a hand-written page was run on the compiler it describes and cites its clause
(`cite.py --check`) or its CONFORMANCE.md determination.

## §5 Keeping the pages true

Each generator writes its chapter from the source it names, so a generated region states what the product states.
`python scripts/doc_audits.py --check` holds the rest (`scripts/docchecks/manual.py` for the hand-written pages,
`scripts/docchecks/reference.py` for the references), and each check fails loudly:

- the generated regions of every reference page are what their generator writes now, and every 1985 catalog rule is on
  exactly one page and mentioned, by id or citation, in that page's Rules section and in no other page's;
- every link of a reference page reaches a page and an anchor, and so does every link of an appendix page (its
  contents and the transcription's own cross-references), each appendix page as `ref_standard.rendered` writes it;
- every §-citation anywhere in `docs/manual/` resolves (`cite.resolve`, the citation checker's own judgment);
- no published page opens a general format with a styled `<pre>`, prints a bare box bar `║` outside code (a level 2
  box is the `l2` mark), and no published page names a path of the source repository outside an HTML comment (§3; the
  "Proven by" lists of conformance-suite tests aside) (`reference.published_findings`). Derived prose that names a path
  (a descriptor's title, a change record's reason) is corrected at its source: the descriptor, or the inventory record
  through a `record_verdicts.py` batch;
- every example a reference page prints is in `tests/doc-facts/reference-examples.json`
  (`doc_audits.py --write-examples`), and the Conformance test `ReferenceExamplesTests` compiles each at the edition and in
  the reference format its info string states, runs it, and requires the page's Output block exactly. The writer
  derives that output from the standard, never from the compiler alone;
- an example whose info string adds `expect=CODE[,CODE...]` is a program that draws diagnostics: it is extracted to the
  same file (`diagnostic_examples`, each code with the severity of its `tests/doc-facts/diagnostics/<CODE>.json`), and
  `ReferenceExamplesTests` requires its compilation to report exactly those codes at those severities, failing when one
  is an error and succeeding when all are warnings. On a diagnostics page every `expect=` names the page's own code,
  the example that runs is the corrected form and must compile with no diagnostic, and a written Example region prints
  both, or carries `<!-- example: none: reason -->` for a code no single source file can draw (CONTRIBUTING.md,
  "Diagnostics pages").

`python scripts/doc_audits.py --reference-coverage` counts the TODO markers each reference page still carries: a report,
and a failure only with `--strict`, which the documentation's first release turns on.

Where a hand-written page states behavior only a run can show, the run is a conformance test that also reads the page's
data: the exit status examples of `run-units.md` are
`StopGobackExitCodeTests.TheManualsExitStatusExamples_AreWhatTheProgramExitsWith`. A page that moves a fact under a
generated chapter leaves it to that chapter's generator.

## §6 Distribution

The decisions and their reasons are in kb/Work PB9982.

| Package | Content | Notes |
|---|---|---|
| `WiseOwl.COBOL` | the compiler as a .NET global tool, command `cobol` | names the package of each platform, one of which `dotnet tool install` fetches |
| `WiseOwl.COBOL.win-x64`, `WiseOwl.COBOL.linux-x64` | the compiler precompiled for the platform | the two platforms CI tests |
| `WiseOwl.COBOL.any` | the portable compiler, for every other platform | runs wherever .NET does; CI tests it on the two above only |
| `WiseOwl.COBOL.Runtime` | the runtime library, for a .NET project that uses it; its symbols beside it | the compiler's version, always |
| `WiseOwl.COBOL.Sdk` | the MSBuild project SDK: a `.cobproj` names it, and `dotnet build` compiles its COBOL sources (§6.1) | fetches the compiler package of the build's platform, at its own version |
| `WiseOwl.COBOL.Templates` | the `dotnet new` templates `cobol-console` and `cobol-library` | each writes a project that names the SDK package at the templates' version |

`scripts/release/packages.py` is the list of them, one entry each with the license it must carry; the proof, the check before a publish
and the order of the push read it there.

**One version.** `VersionPrefix` and `VersionSuffix` in the root `Directory.Build.props` are the version of every package, of
`cobol --version` and of the documentation. The number by which a run unit refuses a module that was compiled against another
interface (`RuntimeAbi.Version`) is not it: that is the runtime project's `AssemblyVersion`, which `scripts/abi_pin.py` raises.

**The publishing workflow** (`.github/workflows/publish.yml`) gets the packages to nuget.org by the mechanism of WiseOwl.Casc and
Demeanor (owner decision). The owner publishes a GitHub release `v<version>`, which is its only trigger that publishes. It first
refuses a release that may not be published (`scripts/release/may_publish.py`): the tag is not the version, its commit is not on
main, the license is not decided (kb/Work PB3159) or a package does not carry it, a page that a user reads still says that no release exists, or the environment
`nuget` does not ask for an approval. Then it packs the packages, makes the docs bundle and the conformance suite
archives (DESIGN-conformance-suite.md §7), and proves them on Linux and on Windows with `scripts/release/prove_release.py`: the
tool installed from the packages compiles and runs programs, a C# program uses the runtime package, COBOL projects are built (§6.1), and every suite archive
runs outside a repository. The job that pushes waits for the approval of a reviewer of the environment `nuget`, and takes only the
files that were made and proven, by their digest. nuget.org gives it a key that is valid for an hour through Trusted
Publishing, so the repository holds none. The docs bundle and the archives are then attached to the release (`scripts/release/attach.py`),
which replaces no file. A version is made of one commit: when nuget.org holds a package of it from another, the release is refused, and
a second attempt only completes the set of the same commit. Started by hand, the workflow is a
rehearsal: it makes and proves the files, and publishes nothing.

**The tool ships the ReadyToRun runtime (owner decision, kb/Work PB2528; DESIGN-test-build-ci §3.16).**
The `WiseOwl.COBOL` package is the CLI's publish output, and that output already carries
`ReadyToRun/<rid>/WiseOwl.Cobol.Runtime.dll` for every platform of `CobolRuntimeReadyToRunIdentifiers` (`win-x64`,
`linux-x64`), the same images the test programs run. The `cobol` command deploys the one for the platform it runs
on beside every compiled program, and the portable runtime on any other platform. The CLI's publish fails if any
image is missing (`CobolAssertReadyToRunRuntimePublished`), so the tool pack needs no step of its own for
them; a further platform is one entry in that property, added when CI tests it. `WiseOwl.COBOL.Runtime`, for programs referenced from a .csproj, is a portable
library package; a project that publishes with `PublishReadyToRun` precompiles it for its own platform.

License metadata (settled): `PackageLicenseFile` `LICENSE`, set once in `Directory.Build.props`, which
also packs the repository's `LICENSE` at the root of every package whose project is packable. Not a
`PackageLicenseExpression`: nuget.org accepts an expression only for an OSI- or FSF-approved license, and the SPDX id
`BUSL-1.1` would drop the license's parameters (the Additional Use Grant, the Change Date and the Change License).
Each package's README is the `PACKAGE.md` of its project: what it is, how to install it and where the manual is.

### §6.1 The MSBuild SDK

**The shape.** `WiseOwl.COBOL.Sdk` is a project SDK package layered on `Microsoft.NET.Sdk`: its `Sdk.props` and `Sdk.targets`
import the .NET SDK's, and it sets `LanguageTargets`, except in the outer build of several target frameworks, to targets of its own that import `Microsoft.Common.targets` and supply
the two targets a language owes it, `CoreCompile` and `CreateManifestResourceNames`. Restore, references, copying, `run`,
`publish`, `pack` and `clean` are the .NET SDK's own. The source is `src/WiseOwl.Cobol.Sdk`.

| Decision | Reason |
|---|---|
| The project extension is `.cobproj` | The .NET SDK takes a project file whose extension ends in `proj`. Visual COBOL uses `.cblproj`, and one extension with two meanings would open the wrong project system. |
| One assembly for a project | A project's output is one assembly everywhere in .NET: a project reference, `run` and `pack` take one. The compiler therefore takes several sources (§6.2). |
| The compiler comes from its own package | The SDK adds a `PackageDownload` of `WiseOwl.COBOL.<platform>`, or `WiseOwl.COBOL.any` elsewhere, at exactly its own version. One copy of the compiler per platform exists, and no tool is installed. |
| The compiler is a process of its own | The task starts `dotnet cobol.dll`. A compilation needs .NET 11 while MSBuild in Visual Studio runs on .NET Framework; in the build's process its working directory and environment would be shared with every other project building there, and the build nodes that stay alive would hold the package's files open. The price is the start of the process: a compilation of a small program takes 1.2 s, and 30 ms in a process that has compiled before. |
| The build reads one report, not text | `--build-report FILE` writes what the compilation read, looked for and did not find, and every diagnostic with its place and page. The task turns it into MSBuild errors and warnings with a help link, and into the record of inputs the next build compares. |
| The main program is named or evident | `StartupObject` names it, as it does for C#. Without it, the only source's first program is, or the first program of the source named as the project is; else the build stops and asks. The order of a wildcard decides nothing. |

**Properties.** An option of the command line is a property whose name is `Cobol` and the option's, and it takes the command
line's values. Where .NET has a property for the same thing the SDK uses that one: `StartupObject`, `OutputType`, `NoWarn`,
`TreatWarningsAsErrors`, `WarningsAsErrors`, `WarningsNotAsErrors`, `DebugType`, the properties of `GenerateAssemblyInfo` and of signing, and the
`EmbeddedResource` items. A property that cannot be honoured is an error, a warning or a line of the manual's page; none is ignored in silence.

**What the assembly states and carries.** The project's attributes are `--assembly-attribute` options, its resources `--resource`, its key
`--key-file`. Each back end writes the metadata, and one writer over the finished image (`AssemblyImage.Finish`) adds the version resource that
Windows shows and then the strong-name signature, so the three back ends cannot differ in either.

**A single file.** The runtime finds a called program in the assemblies of the application's folder. The runtime package's
`buildTransitive` targets therefore keep every assembly that refers to the runtime library out of the bundle, for C# applications too.

**Incremental builds.** `CoreCompile` runs when a source, a referenced assembly, the compiler or an option changed (a file in
`obj/` holds the options), when a file the last compilation read changed, a repository assembly included, when a file it looked for and did not find
is there now, when a repository directory holds other assemblies, or when a file it wrote is gone or was written again since. The record of those is in `obj/` too. A compilation that read the clock is not repeated for that: a build
that recompiled every program that uses WHEN-COMPILED would never be up to date.

**Clean** removes the files the last report names, wherever they are; the .NET SDK's own Clean looks in `bin/` and `obj/` alone.

**Editors.** A design-time build resolves references and compiles nothing. Visual Studio's targets for the managed project system are
imported where they are installed, and `CompileDesignTime`, which they ask of each language, has nothing to answer. The project type
`dotnet sln add` writes is the common project system's. No editor service for COBOL exists.

**The proof** is `scripts/release/prove_msbuild.py`: it writes projects outside the repository, builds them with the packages alone and
compares what they print, report and rebuild with the manual's page `docs/manual/msbuild.md`, whose own examples it builds too. The
release runs all of it. On every change the unit test `MsBuildSdkTests` runs the proofs of the compilation itself with the compiler of the
build, because the compiler's packages take minutes to make.

### §6.2 Several sources, one module

`cobol a.cob b.cob -o app.dll` compiles both into one assembly. They are one compilation group, whose compilation units are
those of every source, and each source is read as though it were compiled alone:

* **Text.** The text stages and their directives run for each source apart: each starts in the initial reference format with
  no directive in force, and nothing a source sets reaches another. The texts are then joined and parsed as one group, with
  the END PROGRAM or END FUNCTION marker that a source's last unit may omit.
* **Order.** A REPOSITORY specifier takes its details from a unit "specified previously" in the group (§2023:12.3.8). Within a
  source that rule holds. The other sources of the command are compilation units compiled apart, and what they define is known to a
  source as the external repository's units are, by a mechanism that is the implementor's (§2023:8.13). So the order of the sources does not
  matter, and two may name each other.
* **Prototypes** precede the other units of their own source (§2023:10.6.2 SR1, asked of each source).
* **`>>COBOL-WORDS`** changes the words of the whole group (§2023:7.3.10), so sources with different ones are refused.
* **The main program** is the one `--main` names, else the first program of the first source given; `--library` makes a
  module with none.

One module for each source was the alternative. It needs an order of compilation and a repository directory between the
modules, gives a referencing C# project several assemblies to reference, and leaves `dotnet run` and `pack` to guess the
main one. What it offers, replacing one program of an application alone, a project per program offers too.
