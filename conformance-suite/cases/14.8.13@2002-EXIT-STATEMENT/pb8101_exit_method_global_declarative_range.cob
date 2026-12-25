      *>--- conformance-case
      *> id: pb8101_exit_method_global_declarative_range
      *> rules: [2002-GR-14.8.13.3-2, 2014-GR-14.9.13.3-2,
      *>    2014-GR-14.6.2.1.1-p3, 2002-GR-14.5.2.1.1-p3]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> kb/Work PB8101. §2002:14.8.13.3 GR2 (§2014:14.9.13.3 GR2 the
      *>   same): "If an EXIT statement is executed within the range of
      *>   a declarative procedure whose USE statement contains the
      *>   GLOBAL phrase and that USE statement is specified in the
      *>   same function, method, or program as the function format,
      *>   method format, or program format EXIT statement
      *>   respectively, the EC-FLOW-GLOBAL-EXIT exception condition is
      *>   set to exist."
      *> LEGAL SHAPE: the statement is barred from the GLOBAL
      *>   declarative itself (§2002:14.8.13.2 SR2), so D-GLOB
      *>   PERFORMs the paragraph of the other section D-GB
      *>   (§2002:14.8.45.2 SR4), and the statement there executes
      *>   within D-GLOB's range. D-GLOB runs for the READ at end of
      *>   file, which has no AT END phrase (§2002:14.8.45.3 GR6).
      *> DERIVATION.
      *>   IN-DECL 10 - the READ at end (status 10) runs D-GLOB.
      *>   IN-GB-P - D-GLOB's PERFORM enters D-GB's paragraph.
      *>   FLOW EC-FLOW-GLOBAL-EXIT - the statement sets the condition,
      *>     which is Fatal (§2002:14.5.12.1.5); its checking is on, so
      *>     D-FLOW runs (§2002:14.5.12.1.2 GR2) and its STOP RUN ends
      *>     the run unit. A return that set nothing would show BACK.
       >>TURN EC-FLOW-GLOBAL-EXIT CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. PB8101AC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb8101a.dat"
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
           USE AFTER EXCEPTION CONDITION EC-USER-PB8101A.
       D-GB-P.
           DISPLAY "IN-GB-P".
           EXIT METHOD.
           DISPLAY "AFTER-EXIT".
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
       END OBJECT.
       END CLASS PB8101AC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8101AM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB8101AC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       01 W-SHOWN PIC X.
       01 O USAGE OBJECT REFERENCE PB8101AC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB8101AC "NEW" RETURNING O.
           INVOKE O "MM" RETURNING W.
           MOVE W TO W-SHOWN.
           DISPLAY "BACK " W-SHOWN.
           STOP RUN.
       END PROGRAM PB8101AM.
