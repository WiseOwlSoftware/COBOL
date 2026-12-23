# docs/conformance/ — the sources of WiseOwl COBOL's conformance statement

This directory holds the conformance statement that ISO/IEC 1989:2023 §2023:4.2.16 requires of an implementation, one
file per entry. The whole statement, `docs/CONFORMANCE.md`, is rendered from these files and is not tracked: run

    python scripts/rendered_views.py conformance

to write it (stamped on its first line; a hand edit of the rendered file is refused by `rendered_views.py --check`), or
`python scripts/spec/conformance_doc.py --check` to render it in memory and name any source out of shape. Edit the files
here, never the rendered whole. Every NuGet package carries the rendered statement at `docs/CONFORMANCE.md`, rendered
at pack time by the `CobolPackConformanceStatement` target in `Directory.Build.props`.

`head.md` is the title and status before section 1. Each section is a directory named by its number, holding `index.md`
(frontmatter `heading:`, and `columns:` for a table section; its body is the section's opening prose), an optional
`epilogue.md` (prose that speaks for the whole section, after its entries), and one file per entry named by the entry's
key. Frontmatter values are JSON, one `<name>: <value>` a line. An index may also name a GENERATOR (`generated:`, one of
`conformance_source.GENERATORS`): the text it computes from tracked data is appended to the section's opening prose in
the rendered whole, and its findings are the sources' findings (section 9's, computed from the 1985 inventory by `scripts/spec/conformance_1985.py`).

| Section | What it holds | One file per |
|---|---|---|
| `1/` | the conformance summary | (prose only) |
| `2/` | Annex A.3, the processor-dependent elements | row `DOC-A.3-<item>`, one an item: `cells:` |
| `3/` | the behavior determinations | determination: `D-<KEY>.md`, the bullet as written |
| `3.1/` | the Annex A.2 undefined cases | determination: `D-<KEY>.md` |
| `3.2/` | the nonstandard extensions (§2023:4.2.10) | extension id: `cells:` |
| `3.3/` to `3.13/`, `3.7.1/` | the COBOL-85 determinations | (prose only) |
| `4/` | the documented non-support facilities and their determinations | block: `order:` (the place it stands), the block as written |
| `5/` | Annex A.4, the optional modules | A.4 module: `cells:` |
| `6/` | maintenance | (prose only) |
| `7/` | Annex A.1, the implementor-defined elements | row `DOC-A.1-<item>`: `cells:`, and a body for a row's extended prose |
| `8/` | the signed derivations (an owner's or a deciding session's signature, kb/Work PB5373) | row `DRV-<rule-id>`: `cells:` |
| `9/` | the COBOL-85 conformance statement (§1985:I.1.5): the claim and its frame, then the computed module table and obsolete list | (prose, `generated: "conformance_1985"`) |
| `9.1/` | the rules the COBOL-85 claim does not support, each with its ground, held to the 1985 rows both ways | row `<rule-id>`: `cells:` |
| `9.2/`, `9.3/` | the COBOL-85 hardware components and character set | (prose only) |
| `10/` | ISO/IEC 1989:2002 Annex B.1, the 2002 implementor-defined elements at `--std 2002` | row `2002-DOC-B.1-<item>`: `cells:` (the `Shares` cell names the §7 row a shared determination is) |
| `11/` | ISO/IEC 1989:2002 Annex B.3, the 2002 processor-dependent elements at `--std 2002` | row `2002-DOC-B.3-<item>`: `cells:` (the `Shares` cell names the §2 row a shared disposition is) |
| `12/` | ISO/IEC 1989:2014 Annex A.1, the 2014 implementor-defined elements at `--std 2014` | row `2014-DOC-A.1-<item>`: `cells:` (`Shares` names the §7 row or rows) |
| `13/` | ISO/IEC 1989:2014 Annex A.3, the 2014 processor-dependent elements at `--std 2014` | row `2014-DOC-A.3-<item>`: `cells:` (`Shares` names the §2 row, `DOC-A.3-<item>`) |
| `14/` | ISO/IEC 1989:2014 Annex A.4, the 2014 optional elements at `--std 2014` | row `2014-DOC-A.4.<list>-<item>`: `cells:` (`Shares` names the §5 row) |

A new determination is a new `3/D-<KEY>.md` (the key unique in the whole statement); a new register row is a new file
in its section. Entries render in natural key order (`DOC-A.1-9` before `DOC-A.1-10`), section 4's blocks by `order:`.
The reader, the layout and the checks are `scripts/spec/conformance_source.py`, whose module documentation is the
design; `docs/rearchitecture/DESIGN-test-build-ci.md` section 3.17.4 says why the statement is one file per entry.
