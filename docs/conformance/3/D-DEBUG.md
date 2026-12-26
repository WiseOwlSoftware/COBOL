- **D-DEBUG — the COBOL-85 debug facility's debugging lines (indicator `D`) and `WITH DEBUGGING MODE`** (owner decisions R56 and R61). ISO/IEC 1989:2023 does not carry the facility: §2023:6.2.2 lists no
  `D` fixed indicator (`cite.py --check 6.2.2 "The following are fixed indicators:"` → OK), so the earlier-edition
  behavior is X3.23-1985's, taken as owner decisions and not from the 2023 text. **Determination:** a debugging line is
  SOURCE — compiled as if the `D` were absent — when the program's SOURCE-COMPUTER paragraph says `WITH DEBUGGING MODE`,
  and a COMMENT line otherwise. The clause is a SOURCE-COMPUTER clause, so it applies to the source unit that specifies
  it and to every source unit contained in it (§2023:12.3.5.4 GR1, `cite.py --check 12.3.5.4` → OK 1), and to nothing else: a
  separate program in the same source does not inherit it. **Edition windows (R61, GnuCOBOL's per-standard dialect
  files, since checked against the edition texts, kb/Work PB7315):** accepted at
  85, where debugging lines and their switch are the Nucleus's (§1985:VI.7.1 p1) and not obsolete; OBSOLETE at 2002 (§2002:G.2 item 2) (COBOL0903 on the clause and on the first line); removed from 2014 (COBOL0902, an error
  under strict, a warning under `--permissive`, where the pre-removal behavior above is kept). **Mechanism (R56, the
  pre-parse token rewriter):** the §2023:6.5 logical conversion cannot decide, because the clause is further down the text
  than the line, so it writes the line as `TextCarrier.DebugLine.Text` plus its program text; COPY
  REPLACING and REPLACE match over that text as if the `D` were absent; the lexer reads the carrier as the hidden
  `DEBUG_LINE` marker and the text as ordinary tokens; and `DebuggingLineRewriter` keeps the line's tokens or moves
  them to the `ABSENT_DEBUG_LINE` channel, per source unit, before any other token pass runs. A continuation line of a
  debugging line is part of it (§2023:6.5 GR6 joins it to its latest logical line), and the literal state it ends in is
  tracked like any source line's, so a debugging line that opens a continued literal gets that literal's continuation
  (before, the line's open literal was forgotten and its continuation line was appended as loose text).
  **A debugging line between the parts of a continued literal, at COBOL-85** (a choice: ISO 2023 has no `D` indicator, and
  GnuCOBOL is followed): a debugging line is a comment line unless the clause says otherwise, and "Comment lines and blank lines may be interspersed among lines containing
  the parts of a literal" (§2023:6.3.5 SR2, `cite.py --check 6.3.5 "Comment lines and blank lines may be interspersed"` → OK),
  so when the line before it leaves a literal open — an open literal, or a floating literal continuation indicator —
  the debugging line does NOT become the latest logical line: the continuation line after it continues the literal, and
  the debugging line keeps a logical line of its own, after the joined one (GnuCOBOL reads the same program without
  `-fdebugging-line` as the joined literal, and rejects it with `-fdebugging-line`, "continuation character expected").
  Under WITH DEBUGGING MODE the line is source, and a source line between the parts of a literal is outside the
  continuation rule (§2023:6.3.5 SR2 lets only comment and blank lines stand there); that program is non-conforming and is
  REJECTED (COBOL3473), at the debugging line's indicator: the walk
  cannot tell the two modes apart, so it passes the line over as it would a comment and NOTES it to the per-compilation
  reference-format diagnostics, `DebuggingLineRewriter` names the lines it keeps as source, and the front end reports
  the ones that were noted (GnuCOBOL 3.2.0 `-fdebugging-line`: "continuation character expected"; witnesses
  `conformance:cases/_unassigned/pb2490-debugging-line-between-literal-parts-source`,
  `unit:LogicalLineBuilderTests.DebuggingLine_PassedOverInALiteral_IsDiagnosedOnlyWhenItIsSource`,
  `unit:DebuggingLineRewriterTests.Rewrite_NamesTheDebuggingLinesThatAreSource_PerUnit`).
  **From COBOL-2002 on the line is refused with or without the clause** (COBOL3473, kb/Work PB7683), because the 2002 text orders
  the two decisions. The logical conversion joins the parts of a literal "before the application of replacing and conditional
  compilation actions" (§2002:6.4 p1), and only "After all COPY and REPLACE statements have been processed" does a debugging line
  have the characteristics of a comment line (§2002:6.2.7 p3; free form §2002:6.3.4 p3). At the conversion it is therefore no
  comment line, and it is "the next line that is not a comment line or a blank line" (§2002:6.2.4 p5): the line after it is not
  the continuation line, and it cannot continue the literal itself, since §2002:6.4 GR5 writes it as a new logical line. The
  walk drops the refused line's text and reads on: a next line that begins with the literal's quotation symbol continues the
  literal past it; any other is a new logical line, never a COBOL2684, and the refused line is then read as the continuation, or
  is itself COBOL2684 when it does not begin with that symbol (§2002:6.1.2.1 SR6). For a literal only a fixed continuation
  indicator continues, the line is refused when such a continuation line follows it. **A literal on a DEBUGGING line that a floating
  indicator continues** is continued by the next debugging line: both are comment without the clause; under it that second line is
  COBOL3473, the strict reading of GR5 (GR9 would append it, and GR5, unlike GR6 and GR8, does not except a continuation line).
  An edition that removed the debugging line keeps the 2002 reading under `--permissive`. Witnesses:
  `conformance:cases/6.2.7@2002-DEBUGGING-LINES/pb7683-debugging-line-in-floating-continued-literal`,
  `conformance:cases/6.2.7@2002-DEBUGGING-LINES/pb7683-debugging-line-continues-literal-mode`,
  `conformance:cases/6.2.7@2002-DEBUGGING-LINES/pb7683-debugging-line-in-fixed-continued-literal`,
  `conformance:cases/6.2.7@2002-DEBUGGING-LINES/pb7683_debugging_lines_continue_debugging_literal`,
  `conformance:cases/6.1.2@2002-FLOATING-INDICATORS/pb7683-debugging-line-no-quotation-symbol`,
  `conformance:cases/6.3.4@2002-DEBUGGING-LINES/pb7683-floating-debugging-line-in-continued-literal`.
  Any other debugging line is the
  latest logical line, so a continuation line after it continues it ("continuation of debugging lines is permitted"); a
  debugging line of spaces is a blank line (§2023:6.5 GR2), never a join target. Witnesses:
  `conformance:cases/_unassigned/pb1914_debugging_line_between_literal_parts`, `conformance:cases/_unassigned/pb1914_debugging_line_continued_under_clause`,
  `unit:LogicalLineBuilderTests.DebuggingLine_*`. The NIST `S` / `Y` letters are the
  `--nist` dialect, not the `D` indicator: they stay comment lines whatever the clause says. A debugging line that
  stands inside an open PICTURE clause or an open subscript or reference-modification region is decided the same way:
 the lexer skips its text in those two modes, and when the line's unit declares the mode the frontend
  blanks the line's carrier and lexes the text again, so the line is source under the clause (`MOVE A(1` / `D    + 2` /
  `) TO B` is `A(1 + 2)`; a `D` line holding the PICTURE string supplies it) and a comment without it. `USE FOR
  DEBUGGING` keeps its own row (accepted at 85, rejected from 2002) and its `--std 85` posture is unchanged. Witnesses:
  `conformance:cases/_unassigned/pb1913_debugging_lines_in_open_regions`, `conformance:cases/_unassigned/pb1913_debugging_lines_in_open_regions_comment`,
  `conformance:cases/VI.4.3@1985-SOURCE-COMPUTER-PARAGRAPH/pb1705_debugging_lines_compiled`, `conformance:cases/VI.4.3@1985-SOURCE-COMPUTER-PARAGRAPH/pb1705_debugging_lines_per_unit`,
  `conformance:cases/_unassigned/pb1705_debugging_lines_copy_replacing`, `conformance:cases/_unassigned/pb1494_debugging_line_85` (no clause: a
  comment), `conformance:cases/_unassigned/pb1705_debugging_mode_obsolete_2002`, `conformance:cases/_unassigned/debugging-mode`,
  `conformance:cases/6.2.2-Fixed-indicators/pb1494-debugging-line-at-2014`, `unit:DebuggingLineRewriterTests`.

  **What a COPY statement on a debugging line introduces, and the two rules of the debugging-line presentation (--std 85).** §1985:XII.2.4 GR9: "each text word introduced appears on a debugging line if the COPY statement begins on a
  debugging line" (`cite.py --check "§1985:XII.2.4 GR9"` → OK), so the library text of a COPY that begins on a debugging line is
  debugging lines, source under the clause and comment without it (§1985:VI.4.3.4 GR4, GR5). `CopyProcessor.ExpandCopiesOneLevel`
  is the one place text is introduced: it writes each non-blank line of the (replaced, nested-expanded) library text behind the
  carrier, and the text after the statement's period on a debugging line keeps its line's kind. Only the carrier is written, so
  `DebuggingLineRewriter` still makes the one decision. §1985:VI.7.3 adds two rules `DebuggingLineRewriter` and the front end now
  check: "A debugging line is only permitted in the separately compiled program after the OBJECT-COMPUTER paragraph" (COBOL7060,
  at the line, with or without the mode: a line that begins before the end of the unit's OBJECT-COMPUTER paragraph, or, in a unit
  with none, before its Data or Procedure Division) and "The content of a debugging line must be such that a syntactically
  correct program is formed with or without the debugging lines being considered as comment lines" (COBOL7061: a program that
  parses with its debugging lines as source is parsed again with them hidden, and reported at the last debugging line before the
  first syntax error of that parse; and the converse: a program that parses with the lines of a unit
  WITHOUT the mode as comment lines is read again with those lines as source (their carriers blanked, the text
  lexed and parsed again and put through the same token and operator screens source text gets, so an unterminated literal, a
  missing separator or an operator's spacing on a hidden debugging line is found too), and reported the same way, by one
  reporter for both directions. The rule reads "with or without" and refuses neither side's program, so each parse is asked, and
  the 1985 text gives no reason to refuse one program form and accept the other. A reading that parses is bound as well,
  check-only, so a syntax rule the binder enforces, a statement format the grammar leaves open such as `ADD 1` with no TO or
  GIVING, is asked of it too: an error that reading draws and the program as written does not is COBOL7061 at the last
  debugging line before it, naming that error, kb/Work PB7393). COBOL7061 is a 1985 rule and binds below
  COBOL-2002 only. The placement rule is every edition's that has debugging lines, each naming its own paragraph
  (`DebuggingLinePlacement`, kb/Work PB7450): COBOL 2002 permits a debugging line "anywhere in a compilation unit after the
  SOURCE-COMPUTER paragraph" (§2002:6.2.7; free form §2002:6.3.4), so at `--std 2002` a line before the end of that paragraph,
  or in a unit with none before its Data or Procedure Division, is COBOL9469, and a line between SOURCE-COMPUTER and
  OBJECT-COMPUTER, which 85 refuses, is in its place. COBOL 2014 removed debugging lines (§2014:E.2 item 19), so from 2014 the
  line itself is the removed construct (COBOL0902) and no placement is asked, under `--permissive` too. A debugging line holding
  only spaces in the program-text area is a blank line at either edition and may stand anywhere. Witnesses:
  `conformance:cases/VI.4.3@1985-SOURCE-COMPUTER-PARAGRAPH/pb5214-debugging-line-copy-no-mode`,
  `conformance:cases/VI.4.3@1985-SOURCE-COMPUTER-PARAGRAPH/pb5214-debugging-line-copy-mode`,
  `conformance:cases/VI.4.3@1985-SOURCE-COMPUTER-PARAGRAPH/pb5212-debugging-line-before-object-computer`,
  `conformance:cases/6.2.7@2002-DEBUGGING-LINES/pb7450-debugging-line-before-source-computer`,
  `conformance:cases/6.2.7@2002-DEBUGGING-LINES/pb7450-debugging-line-between-source-and-object-computer` (accepted at 2002,
  COBOL7060 at 85), `conformance:cases/6.3.4@2002-DEBUGGING-LINES/pb7450-floating-debugging-line-before-source-computer`,
  `conformance:cases/VI.4.3@1985-SOURCE-COMPUTER-PARAGRAPH/pb5212-debugging-line-syntax-both-ways`,
  `conformance:cases/VI.4.3@1985-SOURCE-COMPUTER-PARAGRAPH/pb5466-debugging-line-syntax-no-mode` (the converse; its control
  `pb5466-debugging-line-no-mode-parses-both-ways`).

  **The FLOATING spelling `>>D`** (§2002:6.1.2 Table 1 row 4: "debugging indicator | a debugging line when followed by
  at least one space character"; §2002:6.3.4; §2002:6.1.2.1 SR7 and SR8). The 2014 text removes debugging lines (§2014:E.2 item 19). ISO/IEC 1989:2023 §2023:6.2.3.1 lets a floating
  indicator stand "in fixed-form or free-form reference format" (`cite.py --check 6.2.3.1 "Floating indicators may be used
  in fixed-form or free-form reference format"` → OK) and lists none for debugging, so, like the fixed `D`, the spelling is
  the earlier editions'. It is the SAME facility in a second spelling, so it is the same construct all the way down: the
  §2023:6.5 conversion's `LogicalLineBuilder.TryEmitFloatingDebugging` (called by both reference formats' classifiers) writes
  the indicator as three spaces, so every later character keeps its column, and carries the line as the fixed `D` line is
  carried — `DebuggingLineRewriter`, the PICTURE / subscript re-lex and the between-literal-parts rule (COBOL3473, at the
  indicator's own column) read the carrier, not the indicator. **Determinations:** (a) the indicator is the first
  character-string of the line, after spaces only (SR7), spelled `>>D` or `>>d` (as the fixed indicator's letter is
  read in either case) with NO space inside it and at least one space after it; `>>DISPLAY`, `>> D` and a `>>D` that
  follows program text are no debugging line. (b) "Followed by at least one space" is read literally: in free form a line
  that ENDS in `>>D` is not a debugging line (its next character is the end of the line, not a space) and draws the
  parser's `>>` error as any unknown directive does, while a fixed-form program-text area is space-filled to margin R
  (Annex A.1 item 157), so a bare `>>D` there is followed by spaces and is a debugging line of spaces, a blank line (§2023:6.5 GR2).
  (c) SR8: `>>D` as the first character-string of a line whose indicator area holds the fixed `D` or the continuation
  hyphen is refused, COBOL5770, at the indicator; the line is then read as its fixed indicator says. SR8 is a 2002 rule
  and binds at `--std 2002`, and from 2014 only where `--permissive` keeps the removed indicator (a strict 2014 or 2023 compile refuses the indicator,
  COBOL0902, and nothing more): COBOL-85 has no floating debugging indicator, so a `D` line there holds no indicator of its own and SR8 is not asked
  (no COBOL5770). Its text `>>D` is not source either, and §1985:VI.7.3 requires a debugging line whose program parses with it
  as source as well as without it, so a `D` line holding `>>D` is COBOL7061 at 85, with or without the mode (witness `conformance:cases/_unassigned/pb4298_floating_debugging_text_on_d_line_85`). **Edition window
  (registry row `floating-debugging-indicator-2002`):** introduced WITH the floating indicators at 2002 (COBOL0900 below,
  an error under `--permissive` too), obsolete from 2002 (COBOL0903), removed from 2014 (COBOL0902, an error under strict,
  a warning under `--permissive`, where the facility keeps working); GnuCOBOL 3.2 agrees at both edges (`-std=cobol2002`
  accepts all three of the review's probes, `-std=cobol2014` refuses "debugging indicator does not conform"). Witnesses:
  `conformance:cases/_unassigned/pb4298_floating_debugging_free` (under the clause: runs),
  `conformance:cases/_unassigned/pb4298_floating_debugging_fixed` (no clause: a comment),
  `conformance:cases/_unassigned/pb4298-floating-debugging-below-2002`, `conformance:cases/6.2.3-Floating-indicators/pb4298-floating-debugging-at-2014`,
  `conformance:cases/_unassigned/pb4298-floating-debugging-on-fixed-indicator`, `unit:LogicalLineBuilderTests.FloatingDebuggingIndicator_*`.
