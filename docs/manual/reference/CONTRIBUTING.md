---
title: "Writing the language reference"
description: "The brief for the writers of the WiseOwl COBOL language and diagnostics references: voice, verification and the checks."
draft: true
sidebar:
  order: 99
---
<!-- This page is the writers' brief. It is a draft page: the site does not publish it. -->

This brief is for the writers who fill the pages of the language reference (`reference/1985/`) and the diagnostics
reference (`reference/diagnostics/`). The design is `docs/rearchitecture/DESIGN-USER-DOCUMENTATION.md`, section 4.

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
  transcription is wrong").
- **Rules**: the generator seeds the list of every rule of the standard that belongs to this element, with its id, its
  citation and its text. Rewrite the list as plain prose that a programmer can follow. Group the rules, order them as a
  reader needs them, and merge rules that say one thing. **Every rule must still be named**, by its id
  (`1985-GR-VI.6.19.4-3`) or by its citation, written as a link to the standard appendix (`§1985:VI.6.19.4 GR3`), and only on its own page. The check
  fails when a rule goes missing. To refer to a rule of another element, link its citation and do not write its id.
- **WiseOwl COBOL specifics**: below the generated list of conformance entries, say in prose what WiseOwl COBOL does
  where the standard leaves the choice to the implementor, and link the entry.
- **Examples**: see "Examples" below.

A diagnostics page has two hand regions: **Cause and fix** (what the programmer wrote that draws the diagnostic, and
how to correct it) and **Example** (a short program that draws it, and its corrected form).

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
followed directly by a `text` block of exactly what it displays:

    ```cobol edition=85 format=fixed
           IDENTIFICATION DIVISION.
           PROGRAM-ID. MOVEDEMO.
           ...
    ```

    ```text
    $ 1,234.50
    ```

- `edition` is `85`, `2002`, `2014` or `2023`; `format` is `fixed` or `free`. A COBOL-85 example is fixed form, with
  the program text from column 8, and its Procedure Division starts with a paragraph name.
- Only blank lines may come between the program and its output block.
- Keep an example short: one point, the fewest statements that show it.
- A fragment that is not a whole program goes in a plain `cobol` block (no `edition=`), and nothing checks it.

The MOVE statement page (`1985/procedure-division/move-statement.md`) carries a worked example.

## Checks

Run these before you hand a batch in:

```text
python scripts/docs/ref_language_85.py --write      # refresh the generated regions (your regions are kept)
python scripts/docs/ref_diagnostics.py --write
python scripts/doc_audits.py --write-examples       # extract the examples for the test that runs them
python scripts/doc_audits.py --check                # every documentation check
python scripts/doc_audits.py --reference-coverage   # the TODO markers left, page by page
dotnet test tests/WiseOwl.Cobol.Tests.Conformance --filter "FullyQualifiedName~ReferenceExamplesTests"
```

`doc_audits.py --check` fails when a generated region is stale, a rule is missing from its page or named on another,
a link reaches no page or anchor, a citation does not resolve, or the extracted examples are not the pages' examples.
`ReferenceExamplesTests` fails when an example does not compile or prints anything other than its `text` block.
