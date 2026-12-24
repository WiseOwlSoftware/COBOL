      *>--- conformance-case
      *> id: pb8101_resume_in_method_global_scope
      *> rules: [GR-14.9.33.4-1, 2002-GR-14.8.31.3-1,
      *>     2014-GR-14.9.31.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB8101. §2023:14.9.33.4 GR1 (§2002:14.8.31.3 GR1 and
      *>   §2014:14.9.31.3 GR1 the same): "If the RESUME statement is
      *>   executed within the scope of execution of a global
      *>   declarative, it is the equivalent of the execution of a
      *>   CONTINUE statement." The rule names no kind of source
      *>   element, and a method has declaratives of its own.
      *>   RESUME is barred from the GLOBAL declarative itself (SR2),
      *>   so D-GLOB PERFORMs the paragraph of the other section D-GB.
      *> DERIVATION.
      *>   IN-DECL 10 - the READ at end (status 10) runs D-GLOB.
      *>   IN-GB-P, AFTER-RESUME, BACK-IN-DECL - the RESUME is a
      *>     CONTINUE, so D-GB and D-GLOB run to their ends. A RESUME
      *>     that transferred control would skip the last two lines.
      *>   AFTER-READ 10, BACK 3 - the method goes on after the READ
      *>     and returns its result.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB8101DC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb8101d.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       METHOD-ID. MM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9.
       PROCEDURE DIVISION RETURNING RES.
       DECLARATIVES.
       D-GLOB SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D-GLOB-P.
           DISPLAY "IN-DECL " FS.
           PERFORM D-GB-P.
           DISPLAY "BACK-IN-DECL".
       D-GB SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-PB8101D.
       D-GB-P.
           DISPLAY "IN-GB-P".
           RESUME AT NEXT STATEMENT.
           DISPLAY "AFTER-RESUME".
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
       END CLASS PB8101DC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8101DM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB8101DC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       01 W-SHOWN PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB8101DC "MM" RETURNING W.
           MOVE W TO W-SHOWN.
           DISPLAY "BACK " W-SHOWN.
           STOP RUN.
       END PROGRAM PB8101DM.
