*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1160_resume_in_global_scope
*> rules: [GR-14.9.33.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1160 - a RESUME executed within the scope of
      *> execution of a GLOBAL declarative is a CONTINUE.
      *>
      *> THE RULES.
      *> §2023:14.9.33.4 GR1: "If the RESUME statement is executed within the
      *>   scope of execution of a global declarative, it is the
      *>   equivalent of the execution of a CONTINUE statement."
      *>   OK  §2023:14.9.33.4 GR1  (General rules)
      *> §2023:14.9.49.3 SR4: "Procedure-names within a declarative section
      *>   may be referenced in a different declarative section or in a
      *>   nondeclarative procedure only with a PERFORM statement." - so
      *>   the GLOBAL declarative G may PERFORM the local declarative D,
      *>   and D's RESUME is then executed within G's scope.
      *>   OK  §2023:14.9.49.3 SR4  (Syntax rules)
      *> §2023:14.9.49.4 GR7b with c) and DOC-A.1-218 (docs/CONFORMANCE.md
      *>   §7): after the USE procedure for the failed OPEN (status 35,
      *>   a fatal I-O status) completes, this implementation continues
      *>   at the end of the OPEN statement.
      *>   OK  §2023:14.9.49.4 GR7b  (General rules)
      *>
      *> DERIVATION. Each OPEN of the absent file F fails with status 35
      *> and selects the GLOBAL declarative G (file-name tier, GR3 a)).
      *> G performs D, and D executes a RESUME. Because D runs within G's
      *> scope of execution the RESUME is a CONTINUE, so D falls through
      *> to D-AFTER-RESUME, G falls through to G-END, and control then
      *> reaches the statement after the OPEN. Three arms:
      *>   ARM-N: RESUME AT NEXT STATEMENT  (GR2 would skip the rest of D)
      *>   ARM-P: RESUME AT M2              (GR3 would be a GO TO M2:
      *>                                      M2-JUMPED must never print)
      *>   ARM-C: the OPEN is in a CONTAINED program, so G runs in the
      *>          container's instance on its behalf (GR4 b)); the
      *>          contained program continues after its OPEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1160GR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "no-such-file-pb1160.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F IS GLOBAL.
       01 FREC PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX GLOBAL.
       01 WS-MODE PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       G SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       G1.
           DISPLAY "G-START"
           PERFORM D
           DISPLAY "G-END".
       D SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       D1.
           DISPLAY "D-START"
           IF WS-MODE = "N"
               RESUME AT NEXT STATEMENT
           ELSE
               RESUME AT M2
           END-IF
           DISPLAY "D-AFTER-RESUME".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "ARM-N"
           OPEN INPUT F
           DISPLAY "MAIN-AFTER-OPEN " FS
           MOVE "P" TO WS-MODE
           DISPLAY "ARM-P"
           OPEN INPUT F
           DISPLAY "MAIN-AFTER-OPEN " FS
           DISPLAY "ARM-C"
           CALL "PB1160IN"
           DISPLAY "MAIN-END"
           GOBACK.
       M2.
           DISPLAY "M2-JUMPED"
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1160IN.
       PROCEDURE DIVISION.
       I1.
           OPEN INPUT F
           DISPLAY "INNER-AFTER-OPEN " FS
           GOBACK.
       END PROGRAM PB1160IN.
       END PROGRAM PB1160GR.
*>--- test
*> id: pb141_resume_io
*> rules: [GR-14.9.33.4-2]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB141RS.
      *> kb/Work PB141 - ISO 14.9.33.4 GR3: RESUME AT procedure-name in a
      *> Format-1 USE declarative transfers control there. The file has NO
      *> enabled EC-I-O name, so the verb hook is the PLAIN __IoCheck
      *> (the RESUME statement alone activates the EC model), whose
      *> discarded __RunUse result swallowed the transfer - the program
      *> fell through to the not-reached line.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb141rs-missing.dat"
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-PARA.
           DISPLAY "HANDLER=" WS-ST
           RESUME AT RECOVER-PARA.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           OPEN INPUT F
           DISPLAY "NOT-REACHED".
       RECOVER-PARA.
           DISPLAY "RECOVERED"
           GOBACK.
END PROGRAM PB141RS.
*>--- test
*> id: pb367b_nonfatal_runtime_resume
*> rules: [GR-14.9.33.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB367b - RESUME OUT OF A DECLARATIVE ENTERED FROM A RUNTIME RAISE SITE.
      *> The companion of conformance:cases/14.9.49-USE/pb367b_nonfatal_runtime_dispatch: there the declaratives
      *> complete normally and the interrupted statement finishes; here they RESUME, which is an
      *> explicit transfer of control OUT of that statement.
      *>
      *>  . 14.9.33.4 GR2 a) 1. - RESUME AT NEXT STATEMENT transfers control to "an implicit CONTINUE
      *>    statement [that] immediately follows the end of the statement that was executing when
      *>    control was transferred to the exception processing procedure", and the applicable
      *>    statement "is the one in which the exception condition was raised"; GR2 a) 3. adds that
      *>    for a contained statement it is "the lowest level statement, not the containing statement".
      *>    The first case below is that rule's OWN NOTE 1: "IF a GO TO x ELSE GO TO y END-IF. If an
      *>    exception condition was raised during the evaluation of 'a', transfer would be after the
      *>    END-IF even though control normally would never be passed there." The inverted THROUGH
      *>    range (14.7.8 GR2) is raised during the evaluation of the IF's condition, so NEITHER
      *>    branch runs and control lands after the END-IF => RI-DECL then AFTER-IF, with no
      *>    RI-THEN / RI-ELSE line. (That is the whole point of the NOTE: without the RESUME the
      *>    range is empty and RI-ELSE would run - which is what pb367b_nonfatal_runtime_dispatch
      *>    pins.)
      *>  . 14.9.33.4 GR3 - "If procedure-name-1 is specified, control is transferred to
      *>    procedure-name-1 as if a GO TO procedure-name-1 were executed." The second case raises
      *>    EC-BOUND-OVERFLOW (8.5.1.9.6 GR1) inside a MOVE whose receiving subscript grows a
      *>    dynamic-capacity table past its expected capacity; the declarative resumes at
      *>    RESUMED-P, so BO-NOT-REACHED never displays => BO-DECL then RESUMED-AT.
      *>  . 14.9.49.3 SR3 - a declarative may reference a nondeclarative procedure "only in a RESUME
      *>    statement", which is why RESUMED-P may be named here and nowhere else in these sections.
      *>  . Both declaratives are selected by 14.9.49.4 GR3 e) and neither completes normally
      *>    (14.6.13.1.2 #1 names RESUME), so 14.6.13.1.4 #3's "completes normally" arm does not
      *>    apply and the transfer stands.
      >>TURN EC-BOUND-OVERFLOW CHECKING ON
      >>TURN EC-RANGE-INVALID CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB367BNFR.
      *> INV-RANGE is ordered IN a LOCALE alphabet: §2023:13.18.63.3 SR26 refuses an inverted range whose runtime
      *> collating sequence is known (COBOL2961, kb/Work PB552), and a locale's is not.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TABLE.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 4.
       01 WS-C  PIC X VALUE "M".
          88 INV-RANGE VALUE "Z" THRU "A" IN LOC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-RI SECTION.
           USE AFTER EC EC-RANGE-INVALID.
       D-RI-P.
           DISPLAY "RI-DECL".
           RESUME AT NEXT STATEMENT.
       D-BO SECTION.
           USE AFTER EC EC-BOUND-OVERFLOW.
       D-BO-P.
           DISPLAY "BO-DECL".
           RESUME AT RESUMED-P.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           IF INV-RANGE DISPLAY "RI-THEN" ELSE DISPLAY "RI-ELSE" END-IF.
           DISPLAY "AFTER-IF".
           MOVE 22 TO WS-E (5).
           DISPLAY "BO-NOT-REACHED".
       RESUMED-P.
           DISPLAY "RESUMED-AT".
           GOBACK.
END PROGRAM PB367BNFR.
*>--- test
*> id: pb892-performed-declarative-resume-below-2002
*> rules: [GR-14.9.33.4-2]
*> portable: unverified
*>---
      *> The REJECT half of conformance:cases/14.9.33-RESUME/pb892_performed_declarative_resume
      *> (kb/Work PB892). RESUME (ISO 14.9.33), USE AFTER EXCEPTION
      *> CONDITION (14.9.49) and the >>TURN directive (7.3.25) are all
      *> ISO/IEC 1989:2002 introductions, so at COBOL-85 this source does
      *> not describe a program: the compiler refuses the first construct
      *> the edition does not have with COBOL0900.
       >>TURN EC-USER-RZ CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB892PRN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HZ SECTION. USE AFTER EXCEPTION CONDITION EC-USER-RZ.
       HZ-P.
           ADD 1 TO K.
           DISPLAY "DECL " K.
           IF K = 4
               RESUME AT TAIL-P
           END-IF.
           RESUME AT NEXT STATEMENT.
           DISPLAY "NEVER".
       HZ-Q.
           DISPLAY "HZ-Q " K.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           PERFORM HZ-P 2 TIMES.
           DISPLAY "AFTER-TIMES " K.
           PERFORM HZ.
           DISPLAY "AFTER-SECTION " K.
           PERFORM HZ-P.
           DISPLAY "NOT-REACHED".
           STOP RUN.
       TAIL-P.
           DISPLAY "TAIL " K.
           RAISE EXCEPTION EC-USER-RZ.
           DISPLAY "AFTER-RAISE " K.
           STOP RUN.
*>--- test
*> id: pb892_performed_declarative_resume
*> rules: [GR-14.9.33.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB892 - RESUME in a declarative that a PERFORM in the
      *> NONDECLARATIVE portion executed (ISO 14.9.49.3 SR4 admits the
      *> reference) rather than an exception condition. ISO 14.9.33.4
      *> GR2 b): "If the declarative was not executed because of an
      *> exception condition but was executed instead by a PERFORM
      *> statement in the nondeclarative portion of the source element
      *> that referenced the declarative procedure, the implicit CONTINUE
      *> statement immediately follows the last statement of the
      *> terminating procedure referenced in that PERFORM statement".
      *> GR3: RESUME AT procedure-name is "as if a GO TO procedure-name-1
      *> were executed".
      *>
      *> C1 PERFORM HZ-P 2 TIMES: each RESUME NEXT ends that execution of
      *>    HZ-P, the TIMES phrase goes on - DECL 1, DECL 2, AFTER-TIMES 2.
      *> C2 PERFORM HZ (the section): the terminating procedure is HZ, so
      *>    control continues after HZ's LAST statement - HZ-Q never shows.
      *> C3 PERFORM HZ-P with K = 4: RESUME AT TAIL-P is a GO TO - the
      *>    PERFORM is abandoned and NOT-REACHED never shows.
      *> C4 in TAIL-P the same declarative is entered by an EXCEPTION
      *>    (RAISE): RESUME NEXT continues after the RAISE (GR2 a) 1.).
      *> Before PB892 the performed declarative's RESUME escaped every
      *> frame and the run unit died with an unhandled .NET exception.
       >>TURN EC-USER-RZ CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB892PR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HZ SECTION. USE AFTER EXCEPTION CONDITION EC-USER-RZ.
       HZ-P.
           ADD 1 TO K.
           DISPLAY "DECL " K.
           IF K = 4
               RESUME AT TAIL-P
           END-IF.
           RESUME AT NEXT STATEMENT.
           DISPLAY "NEVER".
       HZ-Q.
           DISPLAY "HZ-Q " K.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           PERFORM HZ-P 2 TIMES.
           DISPLAY "AFTER-TIMES " K.
           PERFORM HZ.
           DISPLAY "AFTER-SECTION " K.
           PERFORM HZ-P.
           DISPLAY "NOT-REACHED".
           GOBACK.
       TAIL-P.
           DISPLAY "TAIL " K.
           RAISE EXCEPTION EC-USER-RZ.
           DISPLAY "AFTER-RAISE " K.
           GOBACK.
END PROGRAM PB892PR.
*>--- test
*> id: pb1148_resume_at_paragraph_after_perform_exit
*> rules: [GR-14.9.33.4-3]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> PB1148 - ISO 14.9.33.4 GR3: "If procedure-name-1 is specified,
      *>   control is transferred to procedure-name-1 as if a GO TO
      *>   procedure-name-1 were executed." A GO TO out of a PERFORM's exit
      *>   paragraph does not return to the PERFORM (14.6.3 rule 1 / 14.9.28.4
      *>   GR5), so a RESUME AT the paragraph that physically follows it does
      *>   not either.
      *> cite.py --check 14.9.33.4 "If procedure-name-1 is specified,
      *>   control is transferred to procedure-name-1 as if a GO TO
      *>   procedure-name-1 were executed" -> OK  14.9.33.4 3)
      *> Derivation: P1 (the PERFORM's exit paragraph) raises
      *>   EC-BOUND-SUBSCRIPT (5 is past the 3 occurrences, checking ON);
      *>   the declarative displays H and resumes AT NEXT-P, the paragraph
      *>   physically next. Control stays at NEXT-P: BACK is never displayed.
      *>   Output: P1, H, NEXT-P.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1148R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC 9(2) OCCURS 3 TIMES.
       01 IDX PIC 9(2) VALUE 5.
       01 R  PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-P.
           DISPLAY "H".
           RESUME AT NEXT-P.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           PERFORM P1
           DISPLAY "BACK"
           GOBACK.
       P1.
           DISPLAY "P1"
           MOVE T (IDX) TO R.
       NEXT-P.
           DISPLAY "NEXT-P"
           GOBACK.
END PROGRAM PB1148R.
*>--- test
*> id: pb1160-resume-in-global-declarative
*> rules: [SR-14.9.33.3-2]
*> portable: unverified
*>---
*> kb/Work PB1160 - §2023:14.9.33.3 SR2 (§2002:14.8.31.2 SR2, the same words): "The RESUME statement shall not be
*> specified in a declarative procedure for which the GLOBAL phrase is specified in the associated USE statement."
*>   OK  §2023:14.9.33.3 SR2  (Syntax rules)    OK  §2002:14.8.31.2 SR2  (Syntax rules)
*> The direct form: a RESUME written in the declarative procedure G whose USE statement carries GLOBAL is refused
*> with COBOL0713. Every statement here exists in 2002, so the refusal witnesses the rule at 2002 as at 2023; the
*> WHEN-phrase form (pb1160-resume-in-when-in-global-declarative) needs the 2023 exception-checking PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1160DIR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "no-such-file-pb1160d.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FREC PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       G SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       G1.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN INPUT F
           STOP RUN.
*>--- test
*> id: pb1160-resume-in-when-in-global-declarative
*> rules: [SR-14.9.33.3-2]
*> portable: unverified
*>---
*> kb/Work PB1160 - §2023:14.9.33.3 SR2 is a FLAT prohibition: "The RESUME statement shall not be specified in a
*> declarative procedure for which the GLOBAL phrase is specified in the associated USE statement."
*>   OK  §2023:14.9.33.3 SR2  (Syntax rules)
*> A RESUME written in a WHEN phrase of an exception-checking PERFORM (§2023:14.9.28.4) is still SPECIFIED in the
*> declarative procedure G whose USE statement carries GLOBAL: SR2 has no exception for a statement nested in a
*> WHEN phrase, and §2023:14.9.33.3 SR1's permission for a WHEN phrase answers a different question (where a RESUME
*> may appear), not whether SR2 is excused. The binder used to ask the WHEN-phrase question first and so let this
*> RESUME through; it is now refused with COBOL0713 exactly as a RESUME written directly in G is.
*> (The exception-checking PERFORM is a COBOL 2023 construct, so 2023 is the introducing edition for this shape;
*> the direct form is pinned by ExceptionConditionConformanceTests.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1160NEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "no-such-file-pb1160n.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FREC PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       G SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       G1.
           PERFORM ADD 1 TO N WHEN EC-SIZE RESUME NEXT STATEMENT
           END-PERFORM.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           STOP RUN.
