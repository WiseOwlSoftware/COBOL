      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4305-exit-program-not-last-at-85
      *> rules: [FMT-14.9.14.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - the edition half of
      *>   pb4305_exit_program_not_last_2002. COBOL-85 required EXIT
      *>   PROGRAM to be the last statement of its sequence of
      *>   imperative statements (2002 Annex F.2 item 50). Expected:
      *>   COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305NEP.
       PROCEDURE DIVISION.
       MAIN-P.
           EXIT PROGRAM
           DISPLAY "AFTER".
      *>--- test
      *> id: pb4305_exit_program_not_last_2002
      *> rules: [FMT-14.9.14.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB4305 - EXIT PROGRAM may stand before other
      *>   statements of its sequence (2002 Annex F.2 item 50);
      *>   executed in a called program it returns control to the
      *>   caller, so the statement after it does not run. Expected:
      *>   "IN" then "BACK". It fails if the program is refused or the
      *>   statement after EXIT PROGRAM runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305EP.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB4305ES"
           DISPLAY "BACK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305ES.
       PROCEDURE DIVISION.
       MAIN-S.
           DISPLAY "IN"
           EXIT PROGRAM
           DISPLAY "NOT REACHED".
       END PROGRAM PB4305ES.
       END PROGRAM PB4305EP.
      *>--- test
      *> id: pb5272-exit-program-before-conditional
      *> rules: [FMT-14.9.14.2]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB5272 - at COBOL-85 EXIT PROGRAM must be the last statement of a consecutive sequence of
      *>   IMPERATIVE statements (§1985:X.5.4.3 SR1: "it must appear as the last statement in that sequence").
      *>   A conditional statement (an IF without END-IF, READ ... AT END, ADD ... ON SIZE ERROR) is not
      *>   imperative (§1985:III.2, Conditional Statement), so it ends the imperative run and may follow EXIT PROGRAM.
      *>   SUBA is called with B = 1 and EXIT PROGRAM returns before the IF is reached; the caller shows BACK.
      *>   The imperative follower stays refused (negative pb4305-exit-program-not-last-at-85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5272MAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB5272SUB" USING B
           DISPLAY "BACK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5272SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC 9.
       PROCEDURE DIVISION USING LB.
       SUB-P.
           EXIT PROGRAM IF LB = 1 DISPLAY "Y".
       END PROGRAM PB5272SUB.
       END PROGRAM PB5272MAIN.
      *>--- test
      *> id: l1_exit_format1_common_endpoint
      *> rules: [GR-14.9.14.4-1]
      *> accept: [85, 2002, 2023]
      *> main: yes
      *>---
      *> ISO §2023:14.9.14.4 GR1 — "An EXIT statement serves only to enable
      *> the user to assign a procedure-name to a given point in a
      *> procedure division. Such an EXIT statement has no other effect
      *> on the compilation or execution."
      *> P-EXIT holds a bare EXIT alone in its paragraph (§2023:14.9.14.3
      *> SR1) and is the common end point of PERFORM P1 THRU P-EXIT.
      *> It is reached two ways — by fall-through from P2 and by GO TO
      *> from P1 — and in NEITHER case may it contribute a line of its
      *> own or alter the flow. The only effect of the statement is
      *> that the paragraph-name P-EXIT can be written as a target.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1EXT01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0 TO W-S.
           PERFORM P1 THRU P-EXIT.
           DISPLAY "AFTER-1".
           MOVE 1 TO W-S.
           PERFORM P1 THRU P-EXIT.
           DISPLAY "AFTER-2".
           STOP RUN.
       P1.
           DISPLAY "P1".
           IF W-S = 1
               GO TO P-EXIT
           END-IF.
       P2.
           DISPLAY "P2".
       P-EXIT.
           EXIT.
      *>--- test
      *> id: pb397_sequence_placement_legal
      *> rules: [SR-14.9.14.3-1, SR-14.9.17.3-2, SR-14.9.42.3-1, 1985-SR-VI.6.15.3-4]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB397 - the three syntax rules stated over a statement SEQUENCE, in every LEGAL position they leave
      *> open. They are present unchanged at all four editions (the three rules carry no edition qualifier in ISO/IEC 1989:2023), so this
      *> is the single positive golden at the earliest edition; the rejected positions are the negatives
      *> pb397-exit-not-alone, pb397-go-to-not-last and pb397-stop-not-last, which name all four editions.
      *>
      *> 14.9.14.3 SR1: "The EXIT statement shall appear in a sentence by itself that shall be the only sentence
      *>   in the paragraph or in a section without paragraphs." EX-PARA below is that paragraph, and EXIT has no
      *>   effect (14.9.14.4 GR1), so PERFORM EX-PARA prints nothing and returns.
      *> 14.9.17.3 SR2: "If a GO TO statement represented by format 1 appears in a consecutive sequence of
      *>   imperative statements within a sentence, it shall appear as the last statement in that sequence."
      *>   Legal: last of its sentence (MAIN-P); the whole THEN phrase of an IF with statements written AFTER the
      *>   END-IF (SEQ-A); last of the ELSE phrase (SEQ-B). A Format 2 GO TO is not constrained by SR2, and when its
      *>   selector is not 1..n control "passes to the next statement in the normal sequence" (14.9.17.4 GR2), so
      *>   the statements written after it run (SEQ-C).
      *> 14.9.42.3 SR1: "The STOP statement shall be specified only as the last statement in any discreet block of
      *>   code." Read as the consecutive sequence (docs/CONFORMANCE.md D-SEQ): last of a THEN phrase followed by
      *>   an ELSE phrase, and last of a THEN phrase followed by statements after the END-IF (SEQ-E). The
      *>   X3.23-1985 STOP literal is not that statement: it communicates the literal to the operator and
      *>   execution continues with the next statement, so a statement after it runs (SEQ-E,
      *>   AFTER-STOP-LITERAL; the literal goes to the operator channel, stderr, not to this output).
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES AND NOT FROM A RUN (N = 1, K starts at 2):
      *>   MAIN-P    prints M1, GO TO SEQ-A.
      *>   SEQ-A     N = 1: the GO TO leaves; "A-MUST-NOT" would print only if it were ignored.
      *>   SEQ-B     N is not 2: the ELSE phrase prints B-ELSE and leaves for SEQ-C.
      *>   SEQ-C     K = 0 selects nothing (GR2), so C-FALL prints; K = 2 selects the second name, SEQ-E.
      *>   SEQ-E     prints E, performs EX-PARA, prints AFTER-EXIT, passes the STOP literal and prints
      *>             AFTER-STOP-LITERAL; the first IF is false (N is not 2) and its
      *>             ELSE prints ELSE-BRANCH; the second IF is true, prints STOP-IN-IF and STOP RUN ends the run
      *>             unit before AFTER-IF-MUST-NOT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB397LEGAL85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       01 K PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "M1" GO TO SEQ-A.
       SEQ-A.
           IF N = 1 GO TO SEQ-B END-IF DISPLAY "A-MUST-NOT".
       SEQ-B.
           IF N = 2
               DISPLAY "B-NOT"
           ELSE
               DISPLAY "B-ELSE"
               GO TO SEQ-C
           END-IF
           DISPLAY "B-MUST-NOT".
       SEQ-C.
           MOVE 0 TO K
           GO TO SEQ-D SEQ-E DEPENDING ON K
           DISPLAY "C-FALL"
           MOVE 2 TO K
           GO TO SEQ-D SEQ-E DEPENDING ON K
           DISPLAY "C-MUST-NOT".
       SEQ-D.
           DISPLAY "D-MUST-NOT".
       SEQ-E.
           DISPLAY "E".
           PERFORM EX-PARA.
           DISPLAY "AFTER-EXIT".
           STOP "OPERATOR-NOTICE" DISPLAY "AFTER-STOP-LITERAL".
           IF N = 2 STOP RUN ELSE DISPLAY "ELSE-BRANCH" END-IF.
           IF N = 1 DISPLAY "STOP-IN-IF" STOP RUN END-IF
           DISPLAY "AFTER-IF-MUST-NOT".
       EX-PARA.
           EXIT.
      *>--- test
      *> id: l1_exit_paragraph_unnamed_paragraph
      *> rules: [SR-14.9.14.3-10]
      *> accept: [2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> ISO §2023:14.9.14.3 SR10 — "The EXIT statement with the PARAGRAPH
      *> phrase may be specified only in a paragraph."
      *> §2023:14.4.3 defines a paragraph as "a paragraph-name followed by a
      *> separator period and by zero, one, or more successive sentences
      *> or, if the paragraph-name is omitted, one or more successive
      *> sentences following the procedure division header or a section
      *> header", so the UNNAMED sentences under a section header ARE a
      *> paragraph and SR10 admits EXIT PARAGRAPH among them. That is
      *> the one shape a too-narrow reading of SR10 would reject, and it
      *> is what the first half of this golden pins.
      *> Execution per §2023:14.9.14.4 GR6: control passes to an implicit
      *> CONTINUE immediately following the last explicit statement of
      *> the CURRENT paragraph, so the rest of that paragraph is skipped
      *> while the next paragraph of the section still runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1EXT02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-K PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       S1 SECTION.
      *> the paragraph-name-OMITTED paragraph of section S1 (§2023:14.4.3)
           DISPLAY "UNNAMED-1".
           IF W-K = 1
               EXIT PARAGRAPH
           END-IF.
           DISPLAY "UNNAMED-2".
       P-NAMED.
           DISPLAY "NAMED-1".
           IF W-K = 1
               EXIT PARAGRAPH
           END-IF.
           DISPLAY "NAMED-2".
       P-LAST.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: pb404-exit-program-in-global-declarative
      *> rules: [SR-14.9.14.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB404. ISO 14.9.14.3 SR2, stated under FORMAT 2 (EXIT PROGRAM): "The EXIT statement shall
      *> not be specified in a declarative procedure for which the GLOBAL phrase is specified in the
      *> associated USE statement." EXIT PROGRAM and USE ... GLOBAL are both 1985 elements, so the rule
      *> applies at EVERY edition - which is why this case rejects at 85 while its GOBACK twin
      *> (pb409-goback-in-global-declarative) cannot, the GOBACK statement being a 2002 introduction.
      *> The 2023 archaic-feature warning on EXIT PROGRAM is a WARNING (Annex F.1); the rejection is SR2's.
      *> It is a FLAT prohibition: 14.9.14.4 has no counterpart to RESUME's 14.9.33.4 GR1, which turns a
      *> RESUME inside a global declarative's DYNAMIC scope into a CONTINUE.
      *> POSITIVE CONTROL: the same declarative without the GLOBAL phrase is accepted -
      *> ExitPlacementContextDriftTests.ReturnStatementInADeclarative_FollowsTheGlobalPhrase row PBGD03.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB404.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "negpb404.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D-PARA.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: l1-exit-raising-ecuser-not-in-pd
      *> rules: [SR-14.9.14.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.14.3 SR3, second paragraph — "If exception-name-1 is
      *> a level-3 exception-name for EC-USER, exception-name-1 shall be
      *> specified in the RAISING phrase of the procedure division
      *> header of the source element in which this EXIT statement is
      *> contained."
      *> EC-USER-L1NOPD is a level-3 EC-USER name (§2023:14.6.13.1.1, the
      *> open EC-USER family) and this procedure division header carries
      *> NO RAISING phrase, so the statement shall be rejected.
      *> POSITIVE CONTROL: 2023/l1_exit_raising_ecuser_listed.cob — the
      *> same shape with the name LISTED in the header shall compile.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGL1XR2.
       PROCEDURE DIVISION.
       MAIN-P.
           EXIT PROGRAM RAISING EXCEPTION EC-USER-L1NOPD.
           STOP RUN.
      *>--- test
      *> id: l1-exit-raising-level2-name
      *> rules: [SR-14.9.14.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.14.3 SR3, first paragraph — "Exception-name-1 shall
      *> be a level-3 exception-name as specified in the rules for
      *> exception conditions specified in 14.6.13.1, Exception
      *> conditions."
      *> EC-BOUND is the LEVEL-2 family name of the EC-BOUND-* group
      *> (§2023:14.6.13.1.1), not a level-3 exception-name, so this EXIT
      *> PROGRAM RAISING shall be rejected at every edition that has the
      *> RAISING phrase (a COBOL-2002 introduction; at 85 the phrase
      *> itself is the diagnostic, which is a different rule).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGL1XR1.
       PROCEDURE DIVISION.
       MAIN-P.
           EXIT PROGRAM RAISING EXCEPTION EC-BOUND.
           STOP RUN.
      *>--- test
      *> id: l1_exit_raising_ecuser_listed
      *> rules: [SR-14.9.14.3-3]
      *> accept: [2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> ISO §2023:14.9.14.3 SR3, second paragraph — the POSITIVE CONTROL for
      *> negative/l1-exit-raising-ecuser-not-in-pd. When the level-3
      *> EC-USER exception-name IS "specified in the RAISING phrase of
      *> the procedure division header of the source element in which
      *> this EXIT statement is contained", SR3 is satisfied and the
      *> statement is legal. Without this control a compiler that
      *> refused EVERY EC-USER name would still pass the negative case.
      *> COMPILE-ONLY on purpose (no .out): what the statement DOES at
      *> run time is §2023:14.9.14.4 GR2/GR3, a different rule. This pins
      *> only the acceptance half of SR3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1EXT04.
       PROCEDURE DIVISION RAISING EC-USER-L1LISTED.
       MAIN-P.
           EXIT PROGRAM RAISING EXCEPTION EC-USER-L1LISTED.
           DISPLAY "OK"
           STOP RUN.
      *>--- test
      *> id: pb1154-exit-perform-cycle-in-f3
      *> rules: [SR-14.9.14.3-8]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.14.3 SR8 — "The CYCLE phrase shall not be specified within an
      *> exception-checking PERFORM statement." An exception-checking PERFORM is
      *> not a loop, so there is no cycle to take.
      *>   cite.py: OK  §2023:14.9.14.3 SR8  (Syntax rules)
      *> The statement is the only violation; the program is otherwise legal.
      *> Expected: COBOL1604, positioned at the offending statement (kb/Work PB1154).
      *> ONLY 2023 is named: the exception-checking PERFORM is new in
      *> COBOL-2023 (Annex E.3.3 item 36).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
               EXIT PERFORM CYCLE
           WHEN EC-SIZE
               DISPLAY "A"
           END-PERFORM.
           STOP RUN.
