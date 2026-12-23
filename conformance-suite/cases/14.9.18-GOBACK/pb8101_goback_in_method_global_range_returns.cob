      *>--- conformance-case
      *> id: pb8101_goback_in_method_global_range_returns
      *> rules: [GR-14.9.18.4-6, GR-14.9.18.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> kb/Work PB8101. §2023:14.9.18.4 GR6 sets EC-FLOW-GLOBAL-GOBACK
      *>   for a GOBACK within the range of a GLOBAL declarative whose
      *>   USE statement "is specified in the same program as the
      *>   GOBACK statement": a method is not a program. No rule of
      *>   the edition sets EC-FLOW-GLOBAL-EXIT. So the GOBACK
      *>   terminates the method, and RES is its result (GR4).
      *>   D-GLOB PERFORMs the paragraph of the other section D-GB
      *>   (§2023:14.9.49.3 SR4), and the GOBACK there executes within
      *>   D-GLOB's range.
      *> DERIVATION.
      *>   IN-DECL 10 - the READ at end (status 10) runs D-GLOB.
      *>   IN-GB-P - D-GLOB's PERFORM enters D-GB's paragraph.
      *>   BACK 3 - the method returned its result. A FLOW line would
      *>     show a condition that no rule sets.
       >>TURN EC-FLOW CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. PB8101CC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb8101c.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 WS-EC PIC X(19).
       PROCEDURE DIVISION.
       METHOD-ID. MM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9.
       PROCEDURE DIVISION RETURNING RES.
       DECLARATIVES.
       D-FLOW SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW.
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
           USE AFTER EXCEPTION CONDITION EC-USER-PB8101C.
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
       END METHOD MM.
       END FACTORY.
       END CLASS PB8101CC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8101CM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB8101CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       01 W-SHOWN PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB8101CC "MM" RETURNING W.
           MOVE W TO W-SHOWN.
           DISPLAY "BACK " W-SHOWN.
           STOP RUN.
       END PROGRAM PB8101CM.
