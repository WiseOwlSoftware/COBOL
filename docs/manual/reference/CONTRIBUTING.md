---
title: "Writing the language reference"
description: "The brief for the writers of the Wise Owl COBOL language and diagnostics references: voice, verification and the checks."
draft: true
sidebar:
  order: 99
---
<!-- This page is the writers' brief. It is a draft page: the site does not publish it. -->

This brief is for the writers who fill the pages of the language reference (`reference/language/` for current COBOL,
`reference/1985/` for COBOL-85) and the diagnostics reference (`reference/diagnostics/`). The design is `docs/rearchitecture/DESIGN-USER-DOCUMENTATION.md`, section 4.

## What you write and what you leave alone

A generator writes each page and rewrites parts of it on every run. You write only between the markers of a hand
region:

```text
<!-- hand:purpose -->
...your text...
<!-- /hand:purpose -->
```

Everything between `<!-- generated:NAME -->` and `<!-- /generated:NAME -->`, and everything outside the markers, is
the generator's: an edit there is lost on the next run, and the check reports the page as stale. Never move, rename or
remove a marker. When a region is done, delete its `TODO(writer)` comment line. The coverage report counts those
lines.

A language reference page has these hand regions:

- **Purpose**: what the element is for and when a program uses it, in a paragraph or two.
- **Syntax**: the general format. The generator seeds it from the transcription and marks it as not yet checked. Check
  it against the printed page (see "Verify" below), correct it where the transcription is wrong, then delete the caution
  block and the TODO line. If the transcription itself is wrong, file the defect too (see "When the compiler or the
  transcription is wrong"). A general format is a bare `<pre>` block (the site sets its line height), the standard's
  high-level boxes marked in it as highlighted rows and words (`ref_standard.boxed` writes them from the transcription's
  `║` bars; a general format keeps the bars as invisible characters, so the diagram holds its shape); a line of running
  text the standard boxes says so in words (`<u>Format 3</u> (high level):`). The check refuses a styled `<pre>` and a
  bare `║` outside code.
- **Rules**: the generator seeds the list of every rule of the standard that belongs to this element, with its id, its
  citation and its text. Rewrite the list as plain prose that a programmer can follow. Group the rules, order them as a
  reader needs them, and merge rules that say one thing. **Every rule must still be named**, by its id
  (`1985-GR-VI.6.19.4-3`) or by its citation, written as a link to the standard appendix (`§1985:VI.6.19.4 GR3`), and only on its own page. The check
  fails when a rule goes missing. To refer to a rule of another element, link its citation and do not write its id.
- **Wise Owl COBOL specifics**: below the generated list of conformance entries, say in prose what Wise Owl COBOL does
  where the standard leaves the choice to the implementor, and link the entry.
- **Examples**: see "Examples" below.

A diagnostics page has two hand regions: **Cause and fix** (what the programmer wrote that draws the diagnostic, and
how to correct it) and **Example** (a short program that draws it, and its corrected form). See "Diagnostics pages"
below.

## Pages of current COBOL

A page of `reference/language/` describes its element as ISO/IEC 1989:2023 defines it and has the sections of the 1985
page of the same name, in the same order. When that page exists, read it first and keep its organization: its order of
topics, its paragraph leads and, where the rule is unchanged, its wording. A reader who knows one finds everything in the
other. Then work from the dossier:

```text
python scripts/docs/ref_language.py --list                                         # the pages and their rules
python scripts/docs/ref_language.py --write procedure-division/move-statement      # begin a page
python scripts/docs/ref_language.py --dossier procedure-division/move-statement    # each rule beside its 2014 and 2002 text
```

- **Rules** state the 2023 rule. Every rule keeps its citation (`§2023:14.9.25.4 GR6`), linked. The seed marks a rule
  that is newer than COBOL 2002; confirm it in the dossier, and say so in the prose, "(since COBOL 2014)", where the
  reader meets it. The mark is a hint, and a rule can be newer than it says.
- **Editions** has a hand region. Say what a program sees with `--std 2014` and `--std 2002`
  that differs from the rules above, one bullet for each difference, with the older edition's citation
  (`§2014:14.9.24.2 SR10`), linked as the dossier prints it. The dossier finds the candidates: a rule in other words, and an older rule that no 2023 rule
  matches. Read each pair, because the match is mechanical and most rewordings change nothing. Leave out a rewording that
  changes nothing. Never infer a difference from a rule's absence: search the older transcription first (the rule may be
  in another clause), and confirm with a program at both editions where a program can show it. Leave out a usage, class or
  element that the older rule does not name only because that edition does not have it. If nothing differs, write
  "The 2014 and 2002 editions state the same rules for the elements they have."
- **Examples** are `edition=2023 format=free` unless the point is another edition or the reference format.
- **Wise Owl COBOL specifics**: explain only the entries a programmer who uses this element needs. The generated list
  names the rest.
- **Length**: as long as the rules need. State a rule once. Do not restate a table in prose.
- The text is for a customer. It names no test, register note, source path or compiler class.

## Voice

- Active and plain. "The MOVE statement copies a value", not "a value is copied by the MOVE statement".
- Short sentences, one idea each. Say what is true, then stop.
- No marketing and no filler: no "powerful", "seamless", "simply", "just" or "easy".
- Present tense, second person when you address the programmer.
- Use the standard's terms (identifier, data item, general rule) as the standard defines them, and link the glossary
  entry the first time a page uses a term a newcomer may not know.
- Never quote a rule loosely. A quotation is the transcription's exact words; anything else is a paraphrase and says so.

## Verify everything

1. **Run every example.** Each example compiles at its edition and prints exactly its expected output. The check runs
   them (see "Checks").
2. **Derive the expected output from the standard,** never from what the compiler prints alone. Work out what the
   rules require, cite them in the prose around the example, and only then run the compiler. If the two disagree, the
   compiler is wrong until the standard says otherwise.
3. **Check the syntax against the printed page** when you have the licensed standard (the private `specs-private`
   submodule): `python scripts/render-spec-page.py <page>` renders the page that prints the general format.
4. **Check every citation.** `python scripts/spec/cite.py --check "§1985:VI.6.19.4 GR3" "the quoted words"` confirms
   that the rule exists and that the quotation is its text. Every §-citation in `docs/manual/` is checked by the audit.

## When the compiler or the transcription is wrong

If the compiler disagrees with the standard, do not document the compiler's behavior as the language. File a
defect note in `kb/Work/` (the repository's register) with the program, the rule, what the standard requires and what
the compiler does, and write the page as the standard requires. Leave the example out until the defect is fixed, or
show it with the output the standard requires and mark it with the defect's note. The check then fails until the
compiler is fixed, which is the point. A transcription error is filed the same way.

## Examples

An example is a complete program in a fenced block whose info string states the edition and the reference format,
followed directly by a `text` block titled "Output" (`text title="Output"`, which the published page prints over the
block) of exactly what it displays:

    ```cobol edition=85 format=fixed
           IDENTIFICATION DIVISION.
           PROGRAM-ID. MOVEDEMO.
           ...
    ```

    ```text title="Output"
    $ 1,234.50
    ```

- `edition` is `85`, `2002`, `2014` or `2023`; `format` is `fixed` or `free`. A COBOL-85 example is fixed form, with
  the program text from column 8, and its Procedure Division starts with a paragraph name.
- Only blank lines may come between the program and its output block.
- Keep an example short: one point, the fewest statements that show it.
- A fragment that is not a whole program goes in a plain `cobol` block (no `edition=`), and nothing checks it.

The MOVE statement page (`1985/procedure-division/move-statement.md`) carries a worked example.

## Diagnostics pages

A diagnostics page (`diagnostics/cobolNNNN.md`) documents one code. Its generated summary states the code's severity,
its rule and its message; you write the two hand regions.

**Cause and fix.** Say what the programmer wrote that draws the code, in terms of the source, not of the compiler.
Cite the rule and quote it exactly where a quotation helps. Then say how to correct the source, every fix that applies
(for an edition gate: compile at the later edition, or rewrite in the targeted one). Where another code takes the rule
over at another edition, link that code's page by its relative address, `../cobol3146/` written as a Markdown link.

**Example.** Two kinds of program, both checked:

1. **The program that draws the code**, with `expect=` in its info string. No output block follows it.

       ```cobol edition=85 format=fixed expect=COBOL1639
              IDENTIFICATION DIVISION.
              ...
       ```

   - `expect=` lists the codes the compilation reports, upper case, comma-separated, no spaces:
     `expect=COBOL1639` or, when the program cannot avoid a second one, `expect=COBOL1639,COBOL0819`. Prefer a program
     that draws the page's code alone.
   - The test compiles it at the edition and requires **exactly** those codes, no more and no fewer, each at the
     severity its page states (an Info record is not counted). When one of them is an error the compilation must fail;
     when all are warnings it must still succeed.
   - `option=strict` before `expect=` compiles the program with `--strict`, and each code it lists is then an error. Use it for source that is
     only warned about, or not reported at all, without an option: `edition=2023 format=fixed option=strict expect=COBOL2633`. The page's text says so.
   - `CODE:warning` marks a code that is an error on its page and a warning here, because the compiler accepts the form:
     `expect=COBOL3150,COBOL0801:warning`.
   - On a diagnostics page, every `expect=` names the page's own code: `expect=COBOL1640` on `cobol1639.md` is a
     finding.
2. **The corrected form**: an ordinary example, with its Output block of what it displays (see "Examples"). On a
   diagnostics page it must also compile with **no diagnostic at all**, not even a warning. Give it a DISPLAY so that
   it shows the fix working; an empty Output block is allowed only for a program that has nothing to show.
   An edition gate may show the same program at the later edition as a corrected form (`edition=2002`).

You may show more than one drawing program (the misspelled name, and the ambiguous one) and more than one corrected
form. A page whose code no single source file compiled with no option or with `--strict` can draw (it needs a command-line option such as
`--flag-extensions`, a second compilation unit, or a source file's raw bytes) carries this line in its Example region in
place of the programs, with the reason, and says in prose how the code is drawn:

    <!-- example: none: it is reported only under --flag-extensions -->

Five pages are worked templates: `cobol1639.md` (an error, two causes), `cobol7609.md` (a warning: the program still
compiles), `cobol0900.md` (an edition gate), `cobol7078.md` (a rule of COBOL-85 alone) and `cobol0865.md` (an I-O
statement rule, whose corrected form writes, deletes and reads a relative file).

Checklist for each diagnostics page:

- [ ] Write the drawing program first and work out from the rule which code it must draw; then compile it
  (`python scripts/orchestrator/run_probe.py --compile-only`) and confirm it draws that code and nothing else. If the
  compiler reports another code as well, simplify the program; if it draws the wrong code or none, the compiler is
  wrong: file the defect (see "When the compiler or the transcription is wrong").
- [ ] Derive the corrected form's output from the standard before running it.
- [ ] Remove both `TODO(writer)` lines. Once the Example region carries no TODO line, the check requires at least one
  `expect=` program of the page's own code and at least one corrected form (or the `example: none:` line).
- [ ] Run the checks below; `ReferenceExamplesTests` compiles every drawing program and runs every corrected form.

## Checks

Run these before you hand a batch in:

```text
python scripts/docs/ref_language.py --write         # refresh the generated regions (your regions are kept)
python scripts/docs/ref_language_85.py --write
python scripts/docs/ref_diagnostics.py --write
python scripts/docs/ref_compiler.py --write     # the command-line reference and the edition matrix
python scripts/docs/ref_runtime.py --write      # the exception conditions and the run-time messages
python scripts/doc_audits.py --write-examples       # extract the examples for the test that runs them
python scripts/doc_audits.py --check                # every documentation check
python scripts/doc_audits.py --reference-coverage   # the TODO markers left, page by page
dotnet test tests/WiseOwl.Cobol.Tests.Conformance --filter "FullyQualifiedName~ReferenceExamplesTests"
```

`doc_audits.py --check` fails when a generated region is stale, a rule is missing from its page or named on another,
a link reaches no page or anchor, a citation does not resolve, or the extracted examples are not the pages' examples.
`ReferenceExamplesTests` fails when an example does not compile or prints anything other than its `text` block, when a
diagnostics page's corrected form reports any diagnostic, and when an `expect=` program reports other codes than it
lists, at another severity, or compiles despite an error (fails despite only warnings).
