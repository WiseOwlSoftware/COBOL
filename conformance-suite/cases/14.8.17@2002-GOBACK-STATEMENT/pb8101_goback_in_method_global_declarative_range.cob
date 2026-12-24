      *>--- conformance-case
      *> id: pb8101_goback_in_method_global_declarative_range
      *> rules: [2002-GR-14.8.17.3-4, 2002-GR-14.8.13.3-2,
      *>     2014-GR-14.9.17.3-4, 2014-GR-14.9.13.3-2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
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
      *> §2002:14.8.17.3 GR4 (§2014:14.9.17.3 GR4 the same): "If a
      *>   GOBACK statement is executed in a method, the method
      *>   operates as if executing an EXIT METHOD statement with the
      *>   RAISING phrase, if any, that is specified in the GOBACK
      *>   statement."
      *> LEGAL SHAPE: the statement is barred from the GLOBAL
      *>   declarative itself (§2002:14.8.17.2 SR1), so D-GLOB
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
       CLASS-ID. PB8101BC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb8101b.dat"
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
           USE AFTER EXCEPTION CONDITION EC-USER-PB8101B.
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
       END CLASS PB8101BC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8101BM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB8101BC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       01 W-SHOWN PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB8101BC "MM" RETURNING W.
           MOVE W TO W-SHOWN.
           DISPLAY "BACK " W-SHOWN.
           STOP RUN.
       END PROGRAM PB8101BM.
