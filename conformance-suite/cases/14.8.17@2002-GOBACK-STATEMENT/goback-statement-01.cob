      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-goback-raise-resume-formats
      *> rules: [2002-FMT-14.8.17.1, 2002-FMT-14.8.28.1, 2002-FMT-14.8.31.1]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.17.1 GOBACK [RAISING {EXCEPTION exception-name-1 |
      *>   identifier-1 | LAST EXCEPTION}] (rendered p.476: GOBACK,
      *>   RAISING, the first EXCEPTION and LAST underlined; the
      *>   EXCEPTION after LAST is not, so it is optional). Written:
      *>   GOBACK (K=1), RAISING EXCEPTION EC-SIZE-OVERFLOW (K=2),
      *>   RAISING OX (K=3), RAISING LAST EXCEPTION (K=4) and RAISING
      *>   LAST (K=5), the last two in a declarative (§2002:14.8.13.2
      *>   SR6, applied through §2002:14.8.17.3 GR1).
      *> §2002:14.8.28.1 RAISE {EXCEPTION exception-name-1 |
      *>   identifier-1} (rendered p.517): both written, in the
      *>   subprogram and the main program.
      *> §2002:14.8.31.1 RESUME AT {NEXT STATEMENT | procedure-name-1}
      *>   (rendered p.526: AT is not underlined, so optional). Written:
      *>   RESUME AT NEXT STATEMENT, RESUME NEXT STATEMENT, RESUME
      *>   procedure-name and RESUME AT procedure-name.
      *> Semantics pinned by the output (2002 text only):
      *>   §2002:14.8.17.3 GR1 - GOBACK in a called program operates as
      *>   EXIT PROGRAM with its RAISING phrase; §2002:14.8.13.3 GR3 -
      *>   the condition is raised in the activating (calling) element:
      *>   a) exception-name-1, b) identifier-1 becomes the current
      *>   exception object, c)1 LAST: the currently raised condition.
      *>   §2002:14.8.28.3 GR1/GR2 - RAISE EXCEPTION raises the named
      *>   condition; RAISE identifier-1 sets EXCEPTION-OBJECT to it.
      *>   §2002:14.8.31.3 GR2a/b - NEXT STATEMENT continues after the
      *>   raising statement, or after the CALL for a propagated one;
      *>   GR3 - procedure-name-1 transfers as GO TO.
      *>   §2002:15.28.2 RV1 - EXCEPTION-STATUS is 31 characters.
      *> DERIVATION of every .out line:
      *>   BACK 1        K=1 plain GOBACK returns to the CALL.
      *>   DECL EC [..]  K=2 raised in the caller (checking on there),
      *>   BACK 2        E-P resumes after the CALL (GR2b).
      *>   DECL OBJ another / BACK 3   K=3 the sub's object is the
      *>                 exception object; O-P sees it is not main's OX
      *>                 and RESUME NEXT STATEMENT returns after the CALL.
      *>   DECL EC [..] / BACK 4   K=4 RAISE in the sub, its EC-SIZE
      *>                 declarative does GOBACK RAISING LAST EXCEPTION.
      *>   DECL EC [..] / BACK 5   K=5 the same with RAISING LAST.
      *>   DECL EC [..] / AFTER RAISE EC   main RAISE EXCEPTION.
      *>   DECL OBJ main's / AFTER RAISE OBJ   main RAISE OX.
      *>   DECL EC [..] / RESUMED AT PROC 2   K=8: RESUME R-TARGET2.
      *>   DECL EC [..] / RESUMED AT PROC 1   K=9: RESUME AT R-TARGET.
      *> CAN FAIL: a form refused, a RAISING lost or raised in the
      *>   callee (no DECL line), LAST raising nothing, a RESUME that
      *>   lands elsewhere (a NOT REACHED line or a missing BACK).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GRR01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2GRRX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K  PIC 9.
       01 OX USAGE OBJECT REFERENCE G2GRRX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-OVERFLOW.
       E-P.
           DISPLAY "DECL EC [" FUNCTION EXCEPTION-STATUS "]"
           IF K = 8
               RESUME R-TARGET2
           END-IF
           IF K = 9
               RESUME AT R-TARGET
           END-IF
           RESUME AT NEXT STATEMENT.
       O-SEC SECTION.
           USE AFTER EXCEPTION OBJECT G2GRRX.
       O-P.
           IF EXCEPTION-OBJECT = OX
               DISPLAY "DECL OBJ main's"
           ELSE
               DISPLAY "DECL OBJ another"
           END-IF
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       M-SEC SECTION.
       M-P.
           >>TURN EC-SIZE-OVERFLOW CHECKING ON
           INVOKE G2GRRX "NEW" RETURNING OX
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 5
               CALL "G2GRRS" USING K
               DISPLAY "BACK " K
           END-PERFORM
           RAISE EXCEPTION EC-SIZE-OVERFLOW
           DISPLAY "AFTER RAISE EC"
           RAISE OX
           DISPLAY "AFTER RAISE OBJ"
           MOVE 8 TO K
           RAISE EXCEPTION EC-SIZE-OVERFLOW
           DISPLAY "NOT REACHED 8".
       R-TARGET2.
           DISPLAY "RESUMED AT PROC 2"
           MOVE 9 TO K
           RAISE EXCEPTION EC-SIZE-OVERFLOW
           DISPLAY "NOT REACHED 9".
       R-TARGET.
           DISPLAY "RESUMED AT PROC 1"
           STOP RUN.
       END PROGRAM G2GRR01.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GRRS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2GRRX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OX USAGE OBJECT REFERENCE G2GRRX.
       LINKAGE SECTION.
       01 K  PIC 9.
       PROCEDURE DIVISION USING K RAISING G2GRRX.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D-P.
           IF K = 5
               GOBACK RAISING LAST
           END-IF
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       S-SEC SECTION.
       S-P.
           >>TURN EC-SIZE-OVERFLOW CHECKING ON
           EVALUATE K
             WHEN 1 GOBACK
             WHEN 2 GOBACK RAISING EXCEPTION EC-SIZE-OVERFLOW
             WHEN 3
                    INVOKE G2GRRX "NEW" RETURNING OX
                    GOBACK RAISING OX
             WHEN OTHER
                    RAISE EXCEPTION EC-SIZE-OVERFLOW
           END-EVALUATE
           GOBACK.
       END PROGRAM G2GRRS.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2GRRX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS G2GRRX.
      *>--- test
      *> id: g2-goback-called-as-exit-program
      *> rules: [2002-GR-14.8.17.3-1]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.17.3 GR1 - a GOBACK executed in a program under the
      *>   control of a calling runtime element: "the program operates as
      *>   if executing an EXIT PROGRAM statement with the RAISING phrase,
      *>   if any, that is specified in the GOBACK statement".
      *> §2002:14.8.13.3 GR6 - "The execution of an EXIT PROGRAM
      *>   statement causes the executing program to terminate, and
      *>   control to return to the calling statement"; shared data "may
      *>   have been changed"; with a RETURNING phrase in the header "the
      *>   value in the data item referenced by that RETURNING phrase
      *>   becomes the result of the program activation".
      *> §2002:14.8.13.3 GR3 - with RAISING "an exception condition is
      *>   raised in the activating runtime element if checking for that
      *>   exception condition is enabled in the activating runtime
      *>   element"; GR3a: exception-name-1 is that condition.
      *> DERIVATION.
      *>  S1: MOVE 7 to the BY REFERENCE item, GOBACK: control returns to
      *>   the CALL, NEVER-1 is not shown: "AFTER-1 7".
      *>  S2: header RETURNING L-R = 42, GOBACK: the CALL's RETURNING item
      *>   receives the result: "AFTER-2 42".
      *>  S3: checking for EC-USER-G2ON is ON in the caller and OFF in S3
      *>   (>>TURN; user conditions are checked only when TURN enables
      *>   them, §2002:14.5.12.1). GOBACK RAISING EXCEPTION EC-USER-G2ON
      *>   raises it in the CALLER: its declarative shows
      *>   CAUGHT-IN-CALLER and RESUME AT NEXT STATEMENT continues after
      *>   the CALL (§2002:14.8.31.3 GR2): "IN-SUB3", "CAUGHT-IN-CALLER",
      *>   "AFTER-3".
      *> CAN FAIL: a GOBACK that ran on (NEVER-n), a lost BY REFERENCE
      *>   change (AFTER-1 1), a lost result (AFTER-2 00), or a RAISING
      *>   judged by the callee's checking (no CAUGHT-IN-CALLER).
      *>   conformance:cases/14.9.14-EXIT/pb408_raising_enablement_locus
      *>   (accept [2002]) adds the disabled-activator and LAST legs.
       >>TURN EC-USER-G2ON CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GOBK01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A  PIC 9  VALUE 1.
       01  WS-R  PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-ON SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-G2ON.
       H-ON-P.
           DISPLAY "CAUGHT-IN-CALLER".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           CALL "G2GOBKS1" USING WS-A.
           DISPLAY "AFTER-1 " WS-A.
           CALL "G2GOBKS2" RETURNING WS-R.
           DISPLAY "AFTER-2 " WS-R.
           CALL "G2GOBKS3".
           DISPLAY "AFTER-3".
           STOP RUN.
       END PROGRAM G2GOBK01.
       >>TURN EC-USER-G2ON CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GOBKS1.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A   PIC 9.
       PROCEDURE DIVISION USING L-A.
       S1-P.
           MOVE 7 TO L-A.
           GOBACK.
           DISPLAY "NEVER-1".
       END PROGRAM G2GOBKS1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GOBKS2.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-R   PIC 99.
       PROCEDURE DIVISION RETURNING L-R.
       S2-P.
           MOVE 42 TO L-R.
           GOBACK.
           DISPLAY "NEVER-2".
       END PROGRAM G2GOBKS2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GOBKS3.
       PROCEDURE DIVISION RAISING EC-USER-G2ON.
       S3-P.
           DISPLAY "IN-SUB3".
           GOBACK RAISING EXCEPTION EC-USER-G2ON.
           DISPLAY "NEVER-3".
       END PROGRAM G2GOBKS3.
      *>--- test
      *> id: pb5715_goback_in_function_global_declarative_range
      *> rules: [2002-GR-14.8.17.3-3]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.17.3 GR3 - "If a GOBACK statement is executed in a
      *>   function, the function operates as if executing an EXIT
      *>   FUNCTION statement with the RAISING phrase, if any, that is
      *>   specified in the GOBACK statement."
      *> §2002:14.8.13.3 GR2 - "If an EXIT statement is executed within
      *>   the range of a declarative procedure whose USE statement
      *>   contains the GLOBAL phrase and that USE statement is
      *>   specified in the same function, method, or program as the
      *>   function format, method format, or program format EXIT
      *>   statement respectively, the EC-FLOW-GLOBAL-EXIT exception
      *>   condition is set to exist." So a GOBACK executed in a
      *>   function within the range of that function's GLOBAL
      *>   declarative sets EC-FLOW-GLOBAL-EXIT (§2014:14.9.13.3 GR2 the
      *>   same; §2023 states no rule that sets it).
      *> LEGAL SHAPE: §2002:14.8.17.2 SR1 bars GOBACK in the GLOBAL
      *>   declarative itself and §2002:14.8.45.2 SR3 bars a reference
      *>   from a declarative to a nondeclarative procedure, so the
      *>   GLOBAL declarative D-GLOB PERFORMs the paragraph of another,
      *>   other declarative section D-GB (§2002:14.8.45.2 SR4), and
      *>   the GOBACK there executes within D-GLOB's range. The >>TURN
      *>   directive precedes every statement it must cover
      *>   (§2002:7.2.19.3 GR4: it applies to the statements that follow
      *>   it in the compilation group).
      *> D-GLOB runs for the READ at end of file (no AT END phrase,
      *>   §2002:14.8.45.3 GR6). EC-FLOW-GLOBAL-EXIT is Fatal
      *>   (§2002:14.5.12.1.5); checking is on and D-FLOW applies, so
      *>   (§2002:14.5.12.1.2 GR2) D-FLOW is executed; its STOP RUN
      *>   is not a normal completion (§2002:14.5.12.1.1 GR1).
      *> DERIVATION.
      *>   IN-DECL 10 - the READ at end (status 10) runs D-GLOB.
      *>   IN-GB-P - D-GLOB's PERFORM enters D-GB's paragraph.
      *>   FLOW EC-FLOW-GLOBAL-EXIT - the GOBACK sets the condition:
      *>     one that did not would return the function result, and the
      *>     caller would display R=3.
      *>   No AFTER-GOBACK, BACK-IN-DECL, AFTER-READ or R=: the GOBACK
      *>     is interrupted, D-FLOW runs and its STOP RUN ends the run.
       >>TURN EC-FLOW-GLOBAL-EXIT CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G5715F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g5715f.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 WS-EC PIC X(19).
       LINKAGE SECTION.
       01 RES PIC 9.
       PROCEDURE DIVISION RETURNING RES.
       DECLARATIVES.
       D-FLOW SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-GLOBAL-EXIT.
       D-FLOW-P.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-EC
           DISPLAY "FLOW " WS-EC.
           STOP RUN.
       D-GLOB SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D-GLOB-P.
           DISPLAY "IN-DECL " FS.
           PERFORM D-GB-P.
           DISPLAY "BACK-IN-DECL".
       D-GB SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-G5715F.
       D-GB-P.
           DISPLAY "IN-GB-P".
           GOBACK.
           DISPLAY "AFTER-GOBACK".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           MOVE 3 TO RES.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           READ F.
           DISPLAY "AFTER-READ " FS.
           CLOSE F.
           GOBACK.
       END FUNCTION G5715F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G5715FM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G5715F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION G5715F TO W.
           DISPLAY "R=" W.
           STOP RUN.
       END PROGRAM G5715FM.
      *>--- test
      *> id: g2_goback_in_method
      *> rules: [2002-GR-14.8.17.3-4]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.17.3 GR4 - "If a GOBACK statement is executed in a
      *>   method, the method operates as if executing an EXIT METHOD
      *>   statement with the RAISING phrase, if any, that is specified
      *>   in the GOBACK statement."
      *> §2002:14.8.13.3 GR7 - EXIT METHOD "causes the executing method
      *>   to terminate, and control to return to the invoking
      *>   statement"; "the value in the data item referenced by the
      *>   RETURNING phrase becomes the result of the method invocation".
      *> §2002:14.8.13.3 GR3 / GR3a - with RAISING EXCEPTION, "an
      *>   exception condition is raised in the activating runtime
      *>   element if checking for that exception condition is enabled
      *>   in the activating runtime element"; it is exception-name-1.
      *> §2002:14.5.12.1.5 - EC-SIZE-OVERFLOW is Fatal; §2002:14.5.12.1.2
      *>   item 2 - checking enabled and an applicable USE: "the
      *>   associated declarative is executed"; its RESUME AT NEXT
      *>   STATEMENT (§2002:14.8.31.3 GR2) continues after the INVOKE.
      *> DERIVATION.
      *>   IN-M1, AFTER-M1 - M1's GOBACK ends the method (GR7): the
      *>     NOT-REACHED-M1 line fails a GOBACK that falls through.
      *>   AFTER-M3 R=042 - M3's GOBACK returns LR (42) as the result;
      *>     a GOBACK that fell through would return 99.
      *>   IN-M2, DECL EC-SIZE-OVERFLOW, AFTER-M2 - M2's GOBACK RAISING
      *>     raises EC-SIZE-OVERFLOW in the invoker (GR3a): its USE
      *>     procedure runs and resumes after the INVOKE. A GOBACK that
      *>     ignored RAISING (the main-program rule, GR2) prints no DECL.
       >>TURN EC-SIZE-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GBK01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2GBK01C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2GBK01C.
       01 R PIC 9(3) VALUE 0.
       01 WS-EC PIC X(16).
       PROCEDURE DIVISION.
       DECLARATIVES.
       HU SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-OVERFLOW.
       HU-P.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-EC
           DISPLAY "DECL " WS-EC.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN.
           INVOKE G2GBK01C "NEW" RETURNING O.
           INVOKE O "M1".
           DISPLAY "AFTER-M1".
           INVOKE O "M3" RETURNING R.
           DISPLAY "AFTER-M3 R=" R.
           INVOKE O "M2".
           DISPLAY "AFTER-M2".
           STOP RUN.
       END PROGRAM G2GBK01.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2GBK01C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       M1-P.
           DISPLAY "IN-M1".
           GOBACK.
           DISPLAY "NOT-REACHED-M1".
       END METHOD M1.
       METHOD-ID. M2.
       PROCEDURE DIVISION.
       M2-P.
           DISPLAY "IN-M2".
           GOBACK RAISING EXCEPTION EC-SIZE-OVERFLOW.
           DISPLAY "NOT-REACHED-M2".
       END METHOD M2.
       METHOD-ID. M3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC 9(3).
       PROCEDURE DIVISION RETURNING LR.
       M3-P.
           MOVE 42 TO LR.
           GOBACK.
           MOVE 99 TO LR.
       END METHOD M3.
       END OBJECT.
       END CLASS G2GBK01C.
      *>--- test
      *> id: g2_goback_global_declarative_range
      *> rules: [2002-GR-14.8.17.3-5]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.17.3 GR5 - "If a GOBACK statement is executed within
      *>   the range of a declarative procedure whose USE statement
      *>   contains the GLOBAL phrase and that USE statement is specified
      *>   in the same program as the GOBACK statement, the
      *>   EC-FLOW-GLOBAL-GOBACK exception condition is set to exist."
      *> LEGAL SHAPE: §2002:14.8.17.2 SR1 bars GOBACK in the GLOBAL
      *>   declarative itself and §2002:14.8.45.2 SR3 bars a reference
      *>   from a declarative to a nondeclarative procedure, so the
      *>   GLOBAL declarative D-GLOB PERFORMs a paragraph of another,
      *>   non-GLOBAL declarative section (§2002:14.8.45.2 SR4), and the
      *>   GOBACK there executes within D-GLOB's range.
      *> D-GLOB runs for the READ at end of file (no AT END phrase,
      *>   §2002:14.8.45.3 GR6). EC-FLOW-GLOBAL-GOBACK is Fatal
      *>   (§2002:14.5.12.1.5); checking is on and D-FLOW applies, so
      *>   (§2002:14.5.12.1.2 GR2) D-FLOW is executed. D-FLOW is a
      *>   different USE procedure from D-GLOB, so §2002:14.8.45.3 GR2
      *>   (EC-FLOW-USE) does not apply. A RESUME there would be a
      *>   CONTINUE (§2002:14.8.31.3 GR1: within the scope of a global
      *>   declarative) and the declarative would complete normally,
      *>   terminating the run unit abnormally; D-FLOW executes STOP RUN
      *>   instead, which is not a normal completion (§2002:14.5.12.1.1
      *>   item 1), so the run ends normally after FLOW.
      *> DERIVATION.
      *>   IN-DECL 10 - the READ at end (status 10) runs D-GLOB.
      *>   IN-GB-P - the PERFORMed paragraph is entered.
      *>   FLOW EC-FLOW-GLOBAL-GOBACK - the GOBACK sets the condition:
      *>     a GOBACK that did not raise would end the run here instead.
      *>   No AFTER-GOBACK, BACK-IN-DECL or AFTER-READ: the GOBACK is
      *>     interrupted, D-FLOW runs, and its STOP RUN ends the run.
       >>TURN EC-FLOW-GLOBAL-GOBACK CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GBK02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2gbk02.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 WS-EC PIC X(21).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FLOW SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-GLOBAL-GOBACK.
       D-FLOW-P.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-EC
           DISPLAY "FLOW " WS-EC.
           STOP RUN.
       D-GLOB SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D-GLOB-P.
           DISPLAY "IN-DECL " FS.
           PERFORM D-GB-P.
           DISPLAY "BACK-IN-DECL".
       D-GB SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-G2GB.
       D-GB-P.
           DISPLAY "IN-GB-P".
           GOBACK.
           DISPLAY "AFTER-GOBACK".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           READ F.
           DISPLAY "AFTER-READ " FS.
           CLOSE F.
           STOP RUN.
       END PROGRAM G2GBK02.
