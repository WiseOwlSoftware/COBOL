*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb407-goback-phrase-repeated
*> rules: [FMT-14.9.18.2]
*> portable: unverified
*>---
      *> kb/Work PB407. ISO 5.2.6.4: "Choice indicators are a pair of bars, |, that enclose a portion of a
      *> general format. When enclosed by braces, one or more of the alternatives contained within the choice
      *> indicators shall be specified, but any single alternative may be specified only once", and the
      *> bracketed form admits ZERO or more on the same terms. 14.9.18.2's tail bracket carries those bars,
      *> so BOTH phrases in EITHER order is legal - and each of them TWICE is not. Rejecting the doubled
      *> phrase is what keeps the relaxation from being an over-acceptance.
      *> 2023 only, because the status phrase written twice here is a COBOL-2023 introduction
      *> (Annex E.3.3 item 32) and below that edition the program is refused for the edition instead.
      *> POSITIVE CONTROL: conformance-suite/cases/14.9.14-EXIT/pb407_goback_general_format.cob - both phrases, each once,
      *> in either order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB407.
       PROCEDURE DIVISION.
       MAIN-PARA.
           GOBACK WITH ERROR STATUS 5 WITH NORMAL STATUS 6.
*>--- test
*> id: pb408-goback-raising-last-below-2002
*> rules: [GR-14.9.18.4-1]
*> portable: unverified
*>---
      *> kb/Work PB408. GOBACK (ISO 14.9.18) and its RAISING phrase are COBOL-2002
      *> introductions, so the whole of 14.9.18.4 GR1 b) - including GR1b3a's
      *> EC-RAISING-NOT-SPECIFIED substitution, whose LAST phrase this statement writes -
      *> has no COBOL-85 spelling at all. The four-compilers rule: the activator-side
      *> enablement behaviour the 2002 positive golden pins shall be unreachable below the
      *> edition that introduced the statement, and the compiler shall say so rather than
      *> accept it.
      *> POSITIVE CONTROL: 2002/pb408_raising_enablement_locus.cob.
      *> ⛔ THE STATEMENT SITS IN A DECLARATIVE PROCEDURE ON PURPOSE (kb/Work PB410): 14.9.18.3 SR5 admits
      *> the LAST phrase "only in a declarative procedure or WHEN phrase of a PERFORM statement", and this
      *> case used to write it in an ordinary paragraph - so from 2002 upward it broke TWO rules and the
      *> edition gate it exists to pin was no longer the only reason it was refused. The USE statement is
      *> 1985-legal, so nothing here but the GOBACK and its RAISING phrase is post-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB408.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "negpb408.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D-PARA.
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           STOP RUN.
*>--- test
*> id: pb892-operand-activation-below-2002
*> rules: [GR-14.9.18.4-1]
*> portable: unverified
*>---
      *> The REJECT half of conformance:cases/14.9.18-GOBACK/pb892_operand_activation_resume
      *> (kb/Work PB892). A condition propagated from an activation written
      *> as an OPERAND needs a user-defined function (ISO 9.4 / 11.5), the
      *> GOBACK RAISING phrase (14.9.18) and USE AFTER EXCEPTION CONDITION
      *> - all ISO/IEC 1989:2002 introductions. At COBOL-85 this source does
      *> not describe a program, so the compiler refuses the FIRST construct
      *> the edition does not have with COBOL0900 rather than activating
      *> the function and dropping the condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB892N85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB892N85F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE X = FUNCTION PB892N85F + 1.
           DISPLAY "X=" X.
           STOP RUN.
       END PROGRAM PB892N85.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB892N85F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R RAISING EC-USER-PBN.
       F-P.
           MOVE 7 TO R.
           GOBACK RAISING EXCEPTION EC-USER-PBN.
       END FUNCTION PB892N85F.
*>--- test
*> id: pb892_operand_activation_resume
*> rules: [GR-14.9.18.4-1, GR-14.9.33.4-2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB892 - a condition a USER-DEFINED FUNCTION propagates
      *> (GOBACK RAISING EXCEPTION) is raised in the ACTIVATING element
      *> wherever the reference is written - ISO 14.9.18.4 GR1 b): "an
      *> exception condition is raised in the activating runtime element
      *> if checking for that exception condition is enabled in the
      *> activating runtime element". A RESUME AT NEXT STATEMENT for it
      *> resumes after the STATEMENT the reference was specified in -
      *> 14.9.33.4 GR2 a) 2. "for an inline invocation or a function
      *> invocation, it is the statement in which the inline invocation
      *> or function invocation was specified", and a) 3. "the lowest
      *> level statement, not the containing statement".
      *>
      *> C1 PERFORM UNTIL condition (per evaluation): DECL, then after
      *>    the PERFORM - BODY-1 never shows (the test is before).
      *> C2 COMPUTE (hoisted): DECL, the COMPUTE is abandoned - X stays 5.
      *> C3 COMPUTE, the declarative completes normally (no RESUME): the
      *>    COMPUTE finishes with the function's result 7 - X = 8
      *>    (GR1 b) "execution continues ... as specified in the rules
      *>    for the activating statement after the result ... is
      *>    returned").
      *> C4 IF condition (hoisted): DECL, then after the IF - no THEN.
      *> C5 a non-first AND operand (per evaluation): after the IF.
      *> C6 the same IF nested in an inline PERFORM: the IF is the lowest
      *>    statement, so IN-6 still shows on both iterations.
      *> C7 RESUME AT procedure-name from a PERFORM UNTIL condition:
      *>    control goes to R-SEVEN (GR3), NEVER-7 does not show.
      *> C8 a SEARCH WHEN condition: after the SEARCH.
       >>TURN EC-USER-PBZ EC-USER-PBC CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB892FZ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R RAISING EC-USER-PBZ.
       FZ-P.
           MOVE 7 TO R.
           GOBACK RAISING EXCEPTION EC-USER-PBZ.
       END FUNCTION PB892FZ.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB892FC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R RAISING EC-USER-PBC.
       FC-P.
           MOVE 7 TO R.
           GOBACK RAISING EXCEPTION EC-USER-PBC.
       END FUNCTION PB892FC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB892M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB892FZ
           FUNCTION PB892FC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99 VALUE 5.
       01 N PIC 9 VALUE 0.
       01 T.
          05 TE PIC 9 OCCURS 3 INDEXED BY TI.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HZ SECTION. USE AFTER EXCEPTION CONDITION EC-USER-PBZ.
       HZ-P.
           DISPLAY "DECL-Z " N.
           IF N = 7
               RESUME AT R-SEVEN
           END-IF.
           RESUME AT NEXT STATEMENT.
       HC SECTION. USE AFTER EXCEPTION CONDITION EC-USER-PBC.
       HC-P.
           DISPLAY "DECL-C " N.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 1 TO N.
           PERFORM UNTIL FUNCTION PB892FZ = 7
               DISPLAY "BODY-1"
           END-PERFORM.
           DISPLAY "AFTER-1".
           MOVE 2 TO N.
           COMPUTE X = FUNCTION PB892FZ + 1.
           DISPLAY "X2=" X.
           MOVE 3 TO N.
           COMPUTE X = FUNCTION PB892FC + 1.
           DISPLAY "X3=" X.
           MOVE 4 TO N.
           IF FUNCTION PB892FZ = 7
               DISPLAY "THEN-4"
           END-IF.
           DISPLAY "AFTER-4".
           MOVE 5 TO N.
           IF X = 8 AND FUNCTION PB892FZ = 7
               DISPLAY "THEN-5"
           END-IF.
           DISPLAY "AFTER-5".
           MOVE 6 TO N.
           PERFORM 2 TIMES
               IF X = 8 AND FUNCTION PB892FZ = 7
                   DISPLAY "THEN-6"
               END-IF
               DISPLAY "IN-6"
           END-PERFORM.
           DISPLAY "AFTER-6".
           MOVE 7 TO N.
           PERFORM UNTIL FUNCTION PB892FZ = 7
               DISPLAY "BODY-7"
           END-PERFORM.
           DISPLAY "NEVER-7".
       R-SEVEN.
           DISPLAY "AT-R-SEVEN".
           MOVE 8 TO N.
           MOVE 1 TO TE (1) TE (2) TE (3).
           SET TI TO 1.
           SEARCH TE
               AT END DISPLAY "END-8"
               WHEN FUNCTION PB892FZ = TE (TI) DISPLAY "FOUND-8"
           END-SEARCH.
           DISPLAY "AFTER-8".
           STOP RUN.
       END PROGRAM PB892M.
*>--- test
*> id: goback_status
*> rules: [GR-14.9.18.4-10]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:14.9.18.2 / §2023:14.9.18.4 GR3 — GOBACK … WITH {ERROR|NORMAL} STATUS [id|lit] (COBOL-2023: annex
      *> item 32 adds to GOBACK the same status phrase STOP allows). In a main program a GOBACK operates as a
      *> STOP statement carrying the status phrase (GR3), so the run unit terminates normally here. The phrase is
      *> parsed, 2023-introduction-gated, and its VALUE wired to the process exit code (§2023:14.9.18.4 GR10 →
      *> RunUnit.ExitStatus → Environment.ExitCode). This stdout golden keeps to NORMAL STATUS 0 (exit 0, which the
      *> golden harness's ExitCode==0 check requires); the nonzero-status exit codes are asserted by
      *> StopGobackExitCodeTests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBSTAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RC  PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "STATUS PHRASE OK".
           GOBACK WITH NORMAL STATUS RC.
*>--- test
*> id: pb4335-goback-returning-below-2002
*> rules: [GR-14.9.18.4-2]
*> portable: unverified
*>---
      *> kb/Work PB4335. GOBACK is a COBOL-2002 introduction and its RETURNING phrase is an implementor extension
      *> gated at the statement's own introduction, so the main-program exit-status use of the extension
      *> (positive control: 2002/pb4335_goback_returning_no_header_item.cob) has no COBOL-85 spelling at all.
      *> The compiler shall say so rather than accept it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB4335.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RC PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "X".
           GOBACK RETURNING RC.
*>--- test
*> id: pb4361-goback-returning-boolean-item
*> rules: [GR-14.9.18.4-2]
*> portable: unverified
*>---
      *> kb/Work PB4361 review round 1 (R1-1). With no header RETURNING item the GOBACK RETURNING extension moves
      *> its operand to the exit status, an elementary integer, so the operand is held to the WHOLE 14.9.25.3
      *> validity question and not to SR1 alone: SR10 and Table 16 make a boolean sending operand "No" to a
      *> numeric receiver, the same COBOL0819 the header-RETURNING arm gives. It used to compile clean and abort
      *> at run time. (Positive control: pb4361_goback_returning_scaled_operand.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB4361B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAGS PIC 1(8) USAGE BIT VALUE B"00000111".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "X".
           GOBACK RETURNING FLAGS.
*>--- test
*> id: pb4361-goback-returning-index-item
*> rules: [GR-14.9.18.4-2]
*> portable: unverified
*>---
      *> kb/Work PB4361. The GOBACK RETURNING extension moves its operand (14.9.18.4 GR2), so the operand is held to
      *> 14.9.25.3 SR1: "The class of identifier-1 or identifier-2 shall not be index, message-tag, object, or
      *> pointer." An index data item is refused as MOVE-class COBOL0809, not as the STATUS phrase COBOL1704 the
      *> program did not write. (Positive control: pb4361_goback_returning_scaled_operand.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB4361.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "X".
           GOBACK RETURNING IX.
*>--- test
*> id: pb4361_goback_returning_scaled_operand
*> rules: [GR-14.9.18.4-2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB4361. GOBACK RETURNING is an IMPLEMENTOR EXTENSION (ISO 14.9.18.2 has no RETURNING phrase), so
      *> 14.9.18.3 SR6 ("Identifier-2 shall reference an integer data item or a data item with usage display or
      *> usage national") governs the WITH ... STATUS phrase only and is no rule of this statement. With no header
      *> RETURNING item the operand is the main program exit status, screened as the sender of the MOVE the
      *> extension stands for (14.9.25.3 SR1: not index, message-tag, object or pointer). A scaled COMP-3 item was
      *> refused under SR6 although the same statement is accepted when a header RETURNING item exists. 14.9.18.4
      *> the run unit passes an integer to the OS: 0.5 truncates to 0 (the implementor determination of CONFORMANCE.md item 192), so the run exits 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4361POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SCALED PIC S9(3)V99 COMP-3 VALUE 0.5.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "RAN".
           GOBACK RETURNING SCALED.
*>--- test
*> id: pb4335_goback_returning_no_header_item
*> rules: [GR-14.9.18.4-2, GR-14.9.18.4-3]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB4335. GOBACK RETURNING is an IMPLEMENTOR EXTENSION (ISO 14.9.18.2 has no RETURNING phrase) and
      *> 14.9.18.4 GR2's activation result exists only "If a RETURNING phrase is specified in the procedure
      *> division header of the program containing the GOBACK statement". Here NEITHER program has a header
      *> RETURNING item, so there is no result to hand over: a called program's GOBACK RETURNING is inert (the
      *> activator just continues, GR2) and a main program's operates as STOP (GR3) whose exit status is the
      *> operand (the extension's GnuCOBOL / Micro Focus meaning). This case used to compile clean and die at
      *> run time with NotImplementedCobolFeatureException in BOTH programs. The golden harness checks only
      *> ExitCode == 0, so the operand is 0 here; the nonzero exit codes are asserted by StopGobackExitCodeTests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4335MAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RC PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "MAIN BEFORE".
           CALL "PB4335SUB".
           DISPLAY "MAIN AFTER".
           GOBACK RETURNING RC.
       END PROGRAM PB4335MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4335SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SUB-CODE PIC 9 VALUE 4.
       PROCEDURE DIVISION.
       P.
           DISPLAY "SUB".
           GOBACK RETURNING SUB-CODE.
       END PROGRAM PB4335SUB.
*>--- test
*> id: goback_raising_main
*> rules: [GR-14.9.18.4-3]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> §2023:14.9.18.4 GR3 (P13 review C3 fix): a GOBACK executed in a program NOT under
      *> the control of a calling runtime element operates as STOP — "A RAISING phrase,
      *> if specified, is ignored." EC-STORAGE-NOT-AVAIL is FATAL (Table 13) and
      *> checking is NOT enabled; before the fix the main-program stage threw the
      *> checking-off fatal-termination arm (§2023:14.6.13.1.3 #8) — the run unit died
      *> loudly. Now the phrase is ignored: BEFORE prints and the run unit terminates
      *> NORMALLY (exit 0). The called-program staging half is unchanged (GR1b — the
      *> EC propagation suite pins it).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBRMAIN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE"
           GOBACK RAISING EXCEPTION EC-STORAGE-NOT-AVAIL.
*>--- test
*> id: any_length_function
*> rules: [GR-14.9.18.4-5]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> ISO 1989:2023 §2023:13.18.2 ANY LENGTH — a FUNCTION's LINKAGE formal (SR4: a BY REFERENCE formal
      *> parameter): the user-defined function returns FUNCTION LENGTH of its ANY LENGTH argument, once
      *> for an X(3) and once for an X(8) argument (GR1 — n tracks each activation's argument).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ALFLENP9AL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       01 L-R PIC 99.
       PROCEDURE DIVISION USING L RETURNING L-R.
       COMPUTE-IT.
           MOVE FUNCTION LENGTH(L) TO L-R.
           GOBACK.
       END FUNCTION ALFLENP9AL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALFNMAINP9AL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALFLENP9AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A3 PIC XXX VALUE "PQR".
       01 A8 PIC X(8) VALUE "PQRSTUVW".
       01 R PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION ALFLENP9AL(A3).
           DISPLAY "F3=" R.
           COMPUTE R = FUNCTION ALFLENP9AL(A8).
           DISPLAY "F8=" R.
           STOP RUN.
       END PROGRAM ALFNMAINP9AL.
