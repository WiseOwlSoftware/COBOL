- **D-FALSE-PATH-NOT-COMPARED — the lines of a false path take no part in COPY REPLACING or REPLACE.** This entry speaks for
  COBOL-2002, COBOL-2014 and COBOL-2023; COBOL-85 has no conditional compilation. When library text holds a `>>IF` or
  `>>EVALUATE` directive, no text-word of a path that is not taken is compared with a REPLACING operand or replaced, and the
  text-words on both sides of an omitted block are contiguous (each directive line between them is a single space,
  `§2023:7.2.3.4 GR9`). The text admits a second reading only of the order of its steps. Reading P: the replacing actions of a
  COPY statement compare the whole library text, because "Any text words in text-1 or text-2 that do not form a compiler
  directive line are subject to the matching and replacing rules of the COPY statement and the REPLACE statement"
  (`§2023:7.3.16.4 GR1`); a match could then start or end in an omitted block, and remove or rewrite text that is compiled.
  Reading Q: the omitted lines are gone first. Step 1 of text manipulation says "Lines that appear in the false path of an IF
  or EVALUATE directive, including library text identified in COPY statements, may be omitted from the expanded compilation
  group" (`§2023:7.2.1`), and COPY replaces in step 2; when the condition is FALSE, "all lines of text-1 are omitted from the
  resultant text" (`§2023:7.3.16.4 GR3`); and an implementor may optimize the processing "as long as the final result is the
  same" (`§2023:7.2.1`), so whether a compiler omits the lines early cannot change the result, which only reading Q
  provides. GR1 then tells the text of a path from the directive lines, which are never replaced (`§2023:7.3.4 GR1`). The words
  of COBOL-2002 (`§2002:7.1`, `§2002:7.2.13.3 GR3`) and COBOL-2014 (`§2014:7.2`, `§2014:7.3.14.3 GR3`) are the same. Wise Owl COBOL takes reading Q. A REPLACE statement likewise acts on the selected text of the whole compilation group. GnuCOBOL 3.2.0, measured (`-std=cobol2002`), gives reading Q for a match across, into and out of an omitted
  `>>IF` block; it does not implement `>>EVALUATE`.
  What is still judged on the library text as written, a false path's lines included: that a literal and a
  constant entry with a FROM phrase are "syntactically correct in the initial source text and library text" (`§2023:7.2.1`), so no
  replacing action makes one correct, on a compiled path either <!-- maintainers: `ReplacedElementSyntax` -->, and that library text
  copied with a REPLACING phrase "shall not contain a COPY statement" (`§2023:7.2.3.4 GR10`).
  <!-- maintainers: Code: `TextManipulationRun.RenderCopybook` selects the lines and `Run.ReplaceSelected` then has the phrase applied. Witnesses:
  `conformance:cases/7.2.3-COPY/pb7902_copy_replacing_across_false_path`,
  `conformance:cases/7.2.3-COPY/pb7902_copy_replacing_selected_lines`,
  `conformance:cases/7.3.13-EVALUATE/pb7902_copy_replacing_unselected_when` and
  `conformance:cases/7.1.2.3@2002-COPY-STATEMENT-GENERAL-RULES/pb7902_copy_replacing_selected_lines_2002`. -->
