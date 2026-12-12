      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c13-if-directive-cce-split
      *> rules: [SR-7.3.16.3-1]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.16.3 SR1 — ">>IF conditional-expression-1 shall begin
      *> on a new line and shall be specified entirely on that line."
      *>   cite.py: OK  §2023:7.3.16.3 SR1  (Syntax rules)
      *> Here the conditional expression "V = 1" is split: ">>IF V ="
      *> on one line and "1" on the next, so it is NOT specified
      *> entirely on the >>IF line.  The >>IF line's operand is then
      *> "V =", which is not a constant-conditional-expression.
      *> Without the split (">>IF V = 1") the program is legal.
       >>DEFINE V AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C13E.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF V =
       1
           DISPLAY "A"
       >>END-IF
           STOP RUN.
      *>--- test
      *> id: l1c13-if-directive-mid-line
      *> rules: [SR-7.3.16.3-1]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.16.3 SR1 — ">>IF conditional-expression-1 shall begin
      *> on a new line and shall be specified entirely on that line."
      *>   cite.py: OK  §2023:7.3.16.3 SR1  (Syntax rules)
      *> The >>IF begins in the middle of a line, after DISPLAY "A",
      *> not on a new line.  (§2023:7.3.3 SR2: "A compiler directive shall
      *> be preceded only by zero, one, or more space characters.")
      *> Starting ">>IF V = 1" on its own line makes it legal.
       >>DEFINE V AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C13G.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "A" >>IF V = 1
           DISPLAY "B"
       >>END-IF
           STOP RUN.
      *>--- test
      *> id: l1c13-if-directive-text1-same-line
      *> rules: [SR-7.3.16.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.16.3 SR2 — "Text-1 shall begin on a new line."
      *>   cite.py: OK  §2023:7.3.16.3 SR2  (Syntax rules)
      *> Text-1 (DISPLAY "A") is written on the >>IF line itself,
      *> after the conditional expression, instead of beginning on a
      *> new line.  (§2023:7.3.3 SR3 likewise lets a directive be followed
      *> only by spaces and an inline comment.)  Moving DISPLAY "A" to
      *> the next line makes the program legal.
       >>DEFINE V AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C13F.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF V = 1 DISPLAY "A"
       >>END-IF
           STOP RUN.
      *>--- test
      *> id: pb5736-if-directive-trailing-comment
      *> rules: [SR-7.3.16.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.3 SR3 - a compiler directive "may be followed only by
      *>   space characters and an optional inline comment". So the >>IF
      *>   operand may end in an inline comment, which a trailing semicolon
      *>   may not (pb5736-if-directive-trailing-semicolon).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5736OK.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 1 *> text-1 follows on the next line
           DISPLAY "A".
       >>ELSE
           DISPLAY "B".
       >>END-IF
           GOBACK.
       END PROGRAM PB5736OK.
      *>--- test
      *> id: pb5736-if-directive-trailing-semicolon
      *> rules: [SR-7.3.16.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.16.3 SR2 - "Text-1 shall begin on a new line."
      *>   cite.py: OK  §2023:7.3.16.3 SR2  (Syntax rules)
      *> ISO §2023:7.3.3 SR3 - a compiler directive "may be followed only by
      *>   space characters and an optional inline comment".
      *>   cite.py: OK  §2023:7.3.3 SR3  (Syntax rules)
      *> The semicolon ending the >>IF line is neither a space character nor
      *> a comment, so the directive line is malformed, exactly as its comma
      *> twin (>>IF 1 = 1,) is. The lexer hid the semicolon, so the line
      *> compiled and ran. Removing the semicolon makes the program legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5736IF.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 1;
           DISPLAY "A".
       >>END-IF
           STOP RUN.
      *>--- test
      *> id: l1c13_if_directive_multiline_texts
      *> rules: [SR-7.3.16.3-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.16.3 SR6 — multi-line text-1/text-2 holding directives
      *> "Text-1 and text-2 may be any kind of source lines, including
      *> compiler directives. Text-1 and text-2 may consist of multiple
      *> lines."
      *>   cite.py: OK  §2023:7.3.16.3 SR6  (Syntax rules)
      *> Selection: §2023:7.3.16.4 GR2 "all lines of text-1 are included in
      *> the resultant text and all lines of text-2 are omitted" (TRUE)
      *>   cite.py: OK  §2023:7.3.16.4 GR2  (General rules)
      *> and GR3 "all lines of text-2 are included in the resultant
      *> text and all lines of text-1 are omitted from the resultant
      *> text" (FALSE).
      *>   cite.py: OK  §2023:7.3.16.4 GR3  (General rules)
      *> DEFINE/IF/EVALUATE are processed only as encountered in the
      *> group being conditionally processed (§2023:7.2.1 Step 2: "the
      *> expanded compilation group is read and the following compiler
      *> directives and substitutions are processed in the order
      *> encountered"), so a >>DEFINE line inside OMITTED text has no
      *> effect and one inside INCLUDED text does.
      *>   cite.py: OK  §2023:7.2.1   (General)
      *> §2023:7.3.8.4.4 GR2 "A defined condition using the IS NOT DEFINED
      *> syntax evaluates TRUE if compilation-variable-name-1 is not
      *> currently defined."
      *>   cite.py: OK  §2023:7.3.8.4.4 GR2  (General rule)
      *>
      *> DERIVATION (SW = 1).
      *> IF #1 (SW = 1, TRUE): text-1 = eleven lines holding a MOVE, a
      *>   DISPLAY, a >>DEFINE INNER AS 5, a nested >>IF/>>ELSE/>>END-IF
      *>   and a nested >>EVALUATE whose WHEN body is a DISPLAY written
      *>   over two lines.  All included (GR2):
      *>     A1 T1          (MOVE then DISPLAY; W is X(8), trailing
      *>                     spaces ignored)
      *>     A2 NESTED-IF   (INNER = 5 is TRUE — the included DEFINE
      *>                     took effect)
      *>     A3 NESTED-EVAL (EVALUATE INNER, WHEN 5)
      *>   text-2 (DISPLAY "BAD-B", a >>DEFINE OUTER, a nested IF) is
      *>   omitted: no BAD-B line, OUTER stays undefined.
      *> IF #2 (SW = 2, FALSE): text-1 (a >>DEFINE INNER AS 9 OVERRIDE,
      *>   DISPLAYs) omitted; text-2, four lines with a nested >>IF and
      *>   a two-line DISPLAY, included (GR3):
      *>     B1 TEXT2-FIRST
      *>     B2 TEXT2-NESTED
      *> After both: OUTER IS NOT DEFINED is TRUE -> OUTER-UNDEFINED;
      *>   INNER is still 5 (the omitted OVERRIDE took no effect) ->
      *>   INNER-IS-5.
       >>DEFINE SW AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C13B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF SW = 1
           MOVE "T1" TO W
           DISPLAY "A1 " W
       >>DEFINE INNER AS 5
       >>IF INNER = 5
           DISPLAY "A2 NESTED-IF"
       >>ELSE
           DISPLAY "BAD-A2"
       >>END-IF
       >>EVALUATE INNER
       >>WHEN 5
           DISPLAY "A3 "
               "NESTED-EVAL"
       >>WHEN OTHER
           DISPLAY "BAD-A3"
       >>END-EVALUATE
       >>ELSE
           DISPLAY "BAD-B"
       >>DEFINE OUTER AS 1
       >>IF SW = 1
           DISPLAY "BAD-B-NESTED"
       >>END-IF
       >>END-IF
       >>IF SW = 2
       >>DEFINE INNER AS 9 OVERRIDE
           DISPLAY "BAD-C"
           DISPLAY "BAD-C2"
       >>ELSE
           DISPLAY "B1 TEXT2-FIRST"
       >>IF INNER = 5
           DISPLAY "B2 "
               "TEXT2-NESTED"
       >>END-IF
       >>END-IF
       >>IF OUTER IS NOT DEFINED
           DISPLAY "OUTER-UNDEFINED"
       >>END-IF
       >>IF INNER = 5
           DISPLAY "INNER-IS-5"
       >>END-IF
           GOBACK.
       END PROGRAM L1C13B.
