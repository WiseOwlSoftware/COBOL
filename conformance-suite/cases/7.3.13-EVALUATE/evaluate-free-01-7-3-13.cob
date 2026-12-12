*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1363-end-evaluate-without-evaluate
*> rules: [FMT-7.3.13.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.13.2 general format: >> EVALUATE, one or more >> WHEN, an optional
*> >> WHEN OTHER, then >> END-EVALUATE (cite.py --check 7.3.13.2 "END-EVALUATE" -> OK).
*> Fixed form. kb/Work PB1363.
*> A >>END-EVALUATE with no open >>EVALUATE closes nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N07.
       PROCEDURE DIVISION.
           DISPLAY "A".
       >>END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1363-omitted-when-truth-malformed
*> rules: [FMT-7.3.13.2]
*> portable: unverified
*>---
*> 7.2.1 requires compiler directives to be syntactically correct in the initial source text, and the false path of an
*> IF directive is part of that text (7.2.1 Step 1: the lines of a false path "may be omitted from the expanded compilation
*> group", which permits not INCORPORATING them, never accepting a malformed directive among them). kb/Work PB1363. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N19.
       PROCEDURE DIVISION.
       >>IF 1 = 2
       >>EVALUATE TRUE
       >>WHEN 1 =
           DISPLAY "A".
       >>END-EVALUATE
       >>END-IF
           STOP RUN.
*>--- test
*> id: pb1363-text-before-first-when
*> rules: [FMT-7.3.13.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.13.2 general format: >> EVALUATE, one or more >> WHEN, an optional
*> >> WHEN OTHER, then >> END-EVALUATE (cite.py --check 7.3.13.2 "END-EVALUATE" -> OK).
*> Fixed form. kb/Work PB1363.
*> Text-1 belongs to a >> WHEN phrase: nothing is written between the EVALUATE and its first WHEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N12.
       PROCEDURE DIVISION.
       >>EVALUATE 1
           DISPLAY "STRAY".
       >>WHEN 1
           DISPLAY "W1".
       >>END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1363-when-without-evaluate
*> rules: [FMT-7.3.13.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.13.2 general format: >> EVALUATE, one or more >> WHEN, an optional
*> >> WHEN OTHER, then >> END-EVALUATE (cite.py --check 7.3.13.2 "END-EVALUATE" -> OK).
*> Fixed form. kb/Work PB1363.
*> A >>WHEN with no open >>EVALUATE belongs to no directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N06.
       PROCEDURE DIVISION.
       >>WHEN 1
           DISPLAY "W1".
           STOP RUN.
*>--- test
*> id: pb1363_omitted_branch_directives_legal
*> rules: [FMT-7.3.13.2, FMT-7.3.16.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 7.2.1 (kb/Work PB1363): compiler directives shall be syntactically correct in the initial source
      *> text, including the false path of an IF directive; a LEGAL directive there is accepted and has no effect. With
      *> V = 1 the outer IF (V = 2) is FALSE, so every directive inside it is parsed and never evaluated: Q is not a
      *> compilation variable, and the operands that name it (Q = 2, Q IS DEFINED) would be evaluation errors in a compiled
      *> branch (7.3.8.4.3) but are only syntax here. The one line the program writes is the DISPLAY after the IF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363OM.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>DEFINE V AS 1
       >>IF V = 2
       >>EVALUATE V
       >>WHEN 1 THRU 3
           DISPLAY "NO1".
       >>WHEN 4
       >>WHEN OTHER
           DISPLAY "NO2".
       >>END-EVALUATE
       >>DEFINE Y AS V + 1 OVERRIDE
       >>DEFINE Z AS OFF
       >>EVALUATE TRUE
       >>WHEN V = 1 AND Q = 2
           DISPLAY "NO3".
       >>WHEN OTHER
       >>END-EVALUATE
       >>LISTING OFF
       >>IF Q IS DEFINED AND Y = 2
           DISPLAY "NO4".
       >>END-IF
       >>END-IF
           DISPLAY "A".
           GOBACK.
END PROGRAM PB1363OM.
*>--- test
*> id: directive_expressions
*> rules: [SR-7.3.13.3-1, SR-7.3.13.3-10, GR-7.3.13.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:7.3.6 / §2023:7.3.7 / §2023:7.3.8 (ledger C2) — compile-time EXPRESSION evaluation in conditional-compilation
      *> directives. >>DEFINE now EVALUATES a MULTI-TOKEN arithmetic operand (was silently bound to its first
      *> token) and a boolean-literal operand (a boolean EXPRESSION operand is a 2023 DEFINE format, kb/Work PB5601); >>IF (a constant-conditional-expression) and >>EVALUATE select
      *> the surviving source lines by the evaluated values. LVL = 2*3+1 = 7; FLG = B"1111".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCEXPR.
       PROCEDURE DIVISION.
       MAIN.
      >>DEFINE LVL AS 2 * 3 + 1
      >>DEFINE FLG AS B"1111"
      >>IF LVL = 7
           DISPLAY "LVL-IS-7".
      >>ELSE
           DISPLAY "LVL-WRONG".
      >>END-IF
      >>IF FLG = B"1111"
           DISPLAY "FLG-ALL-ONES".
      >>END-IF
      >>EVALUATE LVL
      >>WHEN 1 THROUGH 5
           DISPLAY "LOW".
      >>WHEN 6 THROUGH 10
           DISPLAY "MID".
      >>WHEN OTHER
           DISPLAY "HIGH".
      >>END-EVALUATE
           GOBACK.
END PROGRAM CCEXPR.
*>--- test
*> id: pb1364-when-after-match-category-mismatch
*> rules: [SR-7.3.13.3-11]
*> portable: unverified
*>---
*> 7.3.13.3 SR11 (cite.py --check 7.3.13.3 "All operands of one EVALUATE directive shall be of the same category."
*> -> OK 11)) and SR4/SR5/SR6: syntax rules hold for EVERY >>WHEN of the directive, not only for those evaluated
*> before a match. kb/Work PB1364. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1364N01.
       PROCEDURE DIVISION.
       >>EVALUATE 1
       >>WHEN 1
           DISPLAY "W1".
       >>WHEN "A"
           DISPLAY "WA".
       >>END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1364-when-format2-after-match-malformed
*> rules: [SR-7.3.13.3-11, SR-7.3.13.3-16, FMT-7.3.13.2]
*> portable: unverified
*>---
*> 7.3.13.3 SR11 (cite.py --check 7.3.13.3 "All operands of one EVALUATE directive shall be of the same category."
*> -> OK 11)) and SR4/SR5/SR6: syntax rules hold for EVERY >>WHEN of the directive, not only for those evaluated
*> before a match. kb/Work PB1364. Fixed form.
*> Format 2: a later constant-conditional-expression is formed per 7.3.8 whether or not an earlier WHEN matched.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1364N04.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
       >>EVALUATE TRUE
       >>WHEN V = 1
           DISPLAY "W1".
       >>WHEN V = "A"
           DISPLAY "WA".
       >>END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1364-when-after-match-through-non-numeric
*> rules: [SR-7.3.13.3-12]
*> portable: unverified
*>---
*> 7.3.13.3 SR11 (cite.py --check 7.3.13.3 "All operands of one EVALUATE directive shall be of the same category."
*> -> OK 11)) and SR4/SR5/SR6: syntax rules hold for EVERY >>WHEN of the directive, not only for those evaluated
*> before a match. kb/Work PB1364. Fixed form.
*> 7.3.13.3 SR12: a THROUGH phrase needs numeric operands.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1364N03.
       PROCEDURE DIVISION.
       >>EVALUATE 1
       >>WHEN 1
           DISPLAY "W1".
       >>WHEN 2 THRU "Z"
           DISPLAY "W2".
       >>END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1364-when-after-match-arithmetic-formation
*> rules: [SR-7.3.13.3-14]
*> portable: unverified
*>---
*> 7.3.13.3 SR14 (cite.py --check 7.3.13.3 "Arithmetic-expression-1, arithmetic-expression-2, and arithmetic-expression-3 shall be formed in accordance with 7.3.6, Compile-time arithmetic expressions." -> OK 14)):
*> the exponentiation operator is not a compile-time arithmetic operator (7.3.6.2 SR1a), and the rule holds for the
*> arithmetic-expression of EVERY >>WHEN, not only those evaluated before a match. kb/Work PB1364. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1364N07.
       PROCEDURE DIVISION.
       >>EVALUATE 1
       >>WHEN 1
           DISPLAY "W1".
       >>WHEN 2 ** 3
           DISPLAY "W2".
       >>END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1363-omitted-when-object-malformed
*> rules: [SR-7.3.13.3-14, FMT-7.3.13.2]
*> portable: unverified
*>---
*> 7.2.1 requires compiler directives to be syntactically correct in the initial source text, and the false path of an
*> IF directive is part of that text (7.2.1 Step 1: the lines of a false path "may be omitted from the expanded compilation
*> group", which permits not INCORPORATING them, never accepting a malformed directive among them). kb/Work PB1363. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N17.
       PROCEDURE DIVISION.
       >>IF 1 = 2
       >>EVALUATE 1
       >>WHEN 1 +
           DISPLAY "A".
       >>END-EVALUATE
       >>END-IF
           STOP RUN.
*>--- test
*> id: pb1363-omitted-when-through-malformed
*> rules: [SR-7.3.13.3-14, FMT-7.3.13.2]
*> portable: unverified
*>---
*> 7.2.1 requires compiler directives to be syntactically correct in the initial source text, and the false path of an
*> IF directive is part of that text (7.2.1 Step 1: the lines of a false path "may be omitted from the expanded compilation
*> group", which permits not INCORPORATING them, never accepting a malformed directive among them). kb/Work PB1363. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N18.
       PROCEDURE DIVISION.
       >>IF 1 = 2
       >>EVALUATE 1
       >>WHEN 1 THRU
           DISPLAY "A".
       >>END-EVALUATE
       >>END-IF
           STOP RUN.
