*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1364-when-after-match-boolean-formation
*> rules: [SR-7.3.13.3-15]
*> portable: unverified
*>---
*> 7.3.13.3 SR15 (cite.py --check 7.3.13.3 "Boolean-expression-1 and boolean-expression-2 shall be formed in accordance with 7.3.7, Compile-time boolean expressions." -> OK 15)):
*> a boolean operator takes boolean operands (7.3.7.2 SR1), and the rule holds for the boolean-expression of EVERY
*> >>WHEN, not only those evaluated before a match. kb/Work PB1364. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1364N08.
       PROCEDURE DIVISION.
       >>EVALUATE B"1"
       >>WHEN B"1"
           DISPLAY "W1".
       >>WHEN B"1" B-AND 1
           DISPLAY "W2".
       >>END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1363-omitted-evaluate-subject-malformed
*> rules: [SR-7.3.13.3-15, FMT-7.3.13.2]
*> portable: unverified
*>---
*> 7.2.1 requires compiler directives to be syntactically correct in the initial source text, and the false path of an
*> IF directive is part of that text (7.2.1 Step 1: the lines of a false path "may be omitted from the expanded compilation
*> group", which permits not INCORPORATING them, never accepting a malformed directive among them). kb/Work PB1363. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N16.
       PROCEDURE DIVISION.
       >>IF 1 = 2
       >>EVALUATE 1 +
       >>WHEN 1
           DISPLAY "A".
       >>END-EVALUATE
       >>END-IF
           STOP RUN.
*>--- test
*> id: pb1364-when-operand-split-after-match
*> rules: [SR-7.3.13.3-3]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.13.3 SR3 (cite.py --check 7.3.13.3 ">>WHEN operand-2 [THROUGH operand-3] shall begin on a new line and shall
*> be specified entirely on that line." -> OK 3)): the operand `2 +` is continued on the next line, which is malformed, although an
*> earlier WHEN matched. kb/Work PB1364. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1364N06.
       PROCEDURE DIVISION.
       >>EVALUATE 1
       >>WHEN 1
           DISPLAY "W1".
       >>WHEN 2 +
           3
           DISPLAY "W2".
       >>END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1364-when-after-match-text-on-line
*> rules: [SR-7.3.13.3-4]
*> portable: unverified
*>---
*> 7.3.13.3 SR11 (cite.py --check 7.3.13.3 "All operands of one EVALUATE directive shall be of the same category."
*> -> OK 11)) and SR4/SR5/SR6: syntax rules hold for EVERY >>WHEN of the directive, not only for those evaluated
*> before a match. kb/Work PB1364. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1364N02.
       PROCEDURE DIVISION.
       >>EVALUATE 1
       >>WHEN 1
           DISPLAY "W1".
       >>WHEN 2 DISPLAY "W2"
           DISPLAY "W2".
       >>END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1364-when-other-trailing-text-after-match
*> rules: [SR-7.3.13.3-5, SR-7.3.13.3-6, FMT-7.3.13.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.13.3 SR5 (cite.py --check 7.3.13.3 ">>WHEN OTHER shall begin on a new line and shall be specified entirely on
*> that line." -> OK 5)) and SR6 (text-2 begins on a new line): a word after OTHER is neither, and the rule holds although a
*> WHEN already matched. kb/Work PB1364. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1364N05.
       PROCEDURE DIVISION.
       >>EVALUATE 1
       >>WHEN 1
           DISPLAY "W1".
       >>WHEN OTHER DISPLAY "O"
           DISPLAY "O".
       >>END-EVALUATE
           STOP RUN.
*>--- test
*> id: gl2m2_evaldir_directives_in_text
*> rules: [SR-7.3.13.3-8]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:7.3.13.3 SR8 — EVALUATE directive text-1 / text-2 holding
      *>   compiler directives and spanning several lines
      *> Rule: "Text-1 and text-2 may be any kind of source lines,
      *>   including compiler directives. Text-1 and text-2 may consist
      *>   of multiple lines."
      *>   cite.py --check 7.3.13.3 "Text-1 and text-2 may be any kind
      *>     of source lines, including compiler directives. ..." -> OK
      *>     §2023:7.3.13.3 SR8  (Syntax rules)
      *> Selection rules (each -> OK under cite.py --check):
      *>   §2023:7.3.13.4 GR4 (trailing paragraph; cite.py labels it 4) b))
      *>     "If a WHEN phrase evaluates to TRUE, all lines of text-1
      *>     associated with that WHEN phrase are included in the
      *>     resultant text." - and all other text-1 / text-2 omitted.
      *>   §2023:7.3.13.4 GR4b "If the THROUGH phrase is specified, a TRUE
      *>     result is returned if the selection subject lies in the
      *>     inclusive range ..."
      *>   §2023:7.3.13.4 GR8 "For each WHEN phrase in turn, the
      *>     constant-conditional-expression is evaluated in accordance
      *>     with 7.3.8".
      *>   §2023:7.3.13.4 GR9 "If no WHEN phrase evaluates to TRUE,
      *>     all lines of text-2 associated with the WHEN OTHER phrase,
      *>     if specified, are included in the resultant text. All lines
      *>     of text-1 associated with other WHEN phrases are omitted
      *>     from the resultant text."
      *>   §2023:7.3.13.3 SR9 "A nested EVALUATE directive specified in
      *>     text-1 or in text-2 is considered a new EVALUATE directive."
      *>     - so the inner >>WHEN OTHER / >>END-EVALUATE close the INNER
      *>     directive, not the outer one.
      *>   §2023:7.2.1 Step 2: "the expanded compilation group is read and
      *>     the following compiler directives and substitutions are
      *>     processed in the order encountered" - a >>DEFINE inside
      *>     OMITTED text is not in the group read, so it has no effect;
      *>     one inside INCLUDED text does.
      *>   §2023:7.3.8.4.4 GR2 "A defined condition using the IS NOT DEFINED
      *>     syntax evaluates TRUE if compilation-variable-name-1 is not
      *>     currently defined."
      *> Every nested directive below is complete and well formed
      *>   (§2023:7.2.1: compiler directives shall be syntactically correct in
      *>   the initial source text, false paths included).
      *> DERIVATION (L1G2SW = 2):
      *> EVALUATE #1, format 1, subject 2: WHEN 1 is FALSE, WHEN 2 is
      *>   TRUE. Its text-1 is 14 lines: a DISPLAY, a >>DEFINE, a nested
      *>   >>IF/>>ELSE/>>END-IF and a nested format-2 >>EVALUATE whose
      *>   >>WHEN OTHER text-2 is a DISPLAY written over two lines. All
      *>   included (GR4):
      *>     A1 W2-FIRST            the first line of text-1
      *>     A2 NESTED-IF           L1G2IN = 5 is TRUE: the INCLUDED
      *>                            >>DEFINE took effect
      *>     A3 NESTED-EVAL-OTHER   L1G2IN > 9 is FALSE, so the inner
      *>                            WHEN OTHER text-2 (two lines) is
      *>                            included (GR9)
      *>   WHEN 1's text-1 (BAD-W1, >>DEFINE L1G2OUT AS 1) and WHEN
      *>   OTHER's text-2 (BAD-OTHER, >>DEFINE L1G2OUT AS 2) are omitted.
      *> EVALUATE #2, format 2: L1G2SW = 1 is FALSE, so WHEN OTHER's
      *>   text-2 is included (GR9): a DISPLAY and a nested format-1
      *>   >>EVALUATE L1G2IN with a THRU range and a WHEN OTHER:
      *>     B1 OTHER-FIRST
      *>     B2 OTHER-NESTED        5 is not in 1 THRU 4 (GR4 b)), and
      *>                            WHEN 5 is TRUE (GR4 a)); its
      *>                            WHEN OTHER text-2 (BAD-B2-OTHER)
      *>                            is omitted (GR4)
      *>   The omitted text-1 held >>DEFINE L1G2IN AS 9 OVERRIDE.
      *> After both:
      *>     OUT-UNDEFINED          both >>DEFINE L1G2OUT lines were in
      *>                            omitted text
      *>     IN-IS-5                the omitted OVERRIDE took no effect
      *> 2002 dir: the >> compiler-directive facility is refused below
      *>   2002 (COBOL0900).
      *> Editions: Annex E.2 8) changed the end-of-directive omission
      *>   rules (GR6 format 1, GR10 format 2) so that the whole
      *>   condition is true only when both constituent conditions
      *>   are true; before 2023 it held when EITHER held (no WHEN
      *>   TRUE, or no WHEN OTHER encountered).
      *>   cite.py --check E.2 "have been changed to ensure that the
      *>     whole condition is now true only when both of the
      *>     constituent conditions are true" -> OK  §2023:E.2 8)
      *>   EVERY EVALUATE here carries a >>WHEN OTHER, so under either
      *>   wording GR6/GR10 omit nothing GR4/GR9 would include and
      *>   never decide an output line: the .out is the same at
      *>   2002, 2014 and 2023.
       >>DEFINE L1G2SW AS 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1G2M03.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE L1G2SW
       >>WHEN 1
           DISPLAY "BAD-W1"
       >>DEFINE L1G2OUT AS 1
       >>WHEN 2
           DISPLAY "A1 W2-FIRST"
       >>DEFINE L1G2IN AS 5
       >>IF L1G2IN = 5
           DISPLAY "A2 NESTED-IF"
       >>ELSE
           DISPLAY "BAD-A2"
       >>END-IF
       >>EVALUATE TRUE
       >>WHEN L1G2IN > 9
           DISPLAY "BAD-A3"
       >>WHEN OTHER
           DISPLAY "A3 "
               "NESTED-EVAL-OTHER"
       >>END-EVALUATE
       >>WHEN OTHER
           DISPLAY "BAD-OTHER"
       >>DEFINE L1G2OUT AS 2
       >>END-EVALUATE
       >>EVALUATE TRUE
       >>WHEN L1G2SW = 1
       >>DEFINE L1G2IN AS 9 OVERRIDE
           DISPLAY "BAD-C"
       >>WHEN OTHER
           DISPLAY "B1 OTHER-FIRST"
       >>EVALUATE L1G2IN
       >>WHEN 1 THRU 4
           DISPLAY "BAD-B2"
       >>WHEN 5
           DISPLAY "B2 OTHER-NESTED"
       >>WHEN OTHER
           DISPLAY "BAD-B2-OTHER"
       >>END-EVALUATE
       >>END-EVALUATE
       >>IF L1G2OUT IS NOT DEFINED
           DISPLAY "OUT-UNDEFINED"
       >>END-IF
       >>IF L1G2IN = 5
           DISPLAY "IN-IS-5"
       >>END-IF
           GOBACK.
END PROGRAM L1G2M03.
*>--- test
*> id: pb1363-evaluate-closed-in-library-text
*> rules: [SR-7.3.13.3-9, FMT-7.3.13.2]
*> files: [PB1363EV.cpy]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.13.2 general format: >> EVALUATE, one or more >> WHEN, an optional
*> >> WHEN OTHER, then >> END-EVALUATE (cite.py --check 7.3.13.2 "END-EVALUATE" -> OK).
*> Fixed form. kb/Work PB1363.
*> 7.3.13.3 SR9 (cite.py --check 7.3.13.3 "the phrases of a given EVALUATE directive shall all be specified
*> in the same library text or all in source-text" -> OK 9)): the EVALUATE opens in source text, closes in the copybook.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N14.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
       >>EVALUATE V
       >>WHEN 1
           DISPLAY "W1".
           COPY PB1363EV.
           STOP RUN.
*>--- test
*> id: pb1363-evaluate-not-closed
*> rules: [SR-7.3.13.3-9, FMT-7.3.13.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.13.2 general format: >> EVALUATE, one or more >> WHEN, an optional
*> >> WHEN OTHER, then >> END-EVALUATE (cite.py --check 7.3.13.2 "END-EVALUATE" -> OK).
*> Fixed form. kb/Work PB1363.
*> The >>EVALUATE is never closed: >> END-EVALUATE is required.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N11.
       PROCEDURE DIVISION.
       >>EVALUATE 1
       >>WHEN 1
           DISPLAY "W1".
           STOP RUN.
*>--- test
*> id: pb1363-evaluate-when-after-when-other
*> rules: [SR-7.3.13.3-9, FMT-7.3.13.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.13.2 general format: >> EVALUATE, one or more >> WHEN, an optional
*> >> WHEN OTHER, then >> END-EVALUATE (cite.py --check 7.3.13.2 "END-EVALUATE" -> OK).
*> Fixed form. kb/Work PB1363.
*> The optional >> WHEN OTHER comes after every >> WHEN, immediately before >> END-EVALUATE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N09.
       PROCEDURE DIVISION.
       >>EVALUATE 1
       >>WHEN OTHER
           DISPLAY "O1".
       >>WHEN 1
           DISPLAY "W1".
       >>END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1363-evaluate-when-other-twice
*> rules: [SR-7.3.13.3-9, FMT-7.3.13.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.13.2 general format: >> EVALUATE, one or more >> WHEN, an optional
*> >> WHEN OTHER, then >> END-EVALUATE (cite.py --check 7.3.13.2 "END-EVALUATE" -> OK).
*> Fixed form. kb/Work PB1363.
*> [ >> WHEN OTHER [ text-2 ] ] is ONE optional phrase: a second one is not in the format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N08.
       PROCEDURE DIVISION.
       >>EVALUATE 1
       >>WHEN 2
           DISPLAY "W2".
       >>WHEN OTHER
           DISPLAY "O1".
       >>WHEN OTHER
           DISPLAY "O2".
       >>END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1363-evaluate-without-when
*> rules: [SR-7.3.13.3-9, FMT-7.3.13.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.13.2 general format: >> EVALUATE, one or more >> WHEN, an optional
*> >> WHEN OTHER, then >> END-EVALUATE (cite.py --check 7.3.13.2 "END-EVALUATE" -> OK).
*> Fixed form. kb/Work PB1363.
*> The >> WHEN group is required ({ >> WHEN ... } ...): one or more.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N10.
       PROCEDURE DIVISION.
       >>EVALUATE 1
       >>END-EVALUATE
           DISPLAY "A".
           STOP RUN.
