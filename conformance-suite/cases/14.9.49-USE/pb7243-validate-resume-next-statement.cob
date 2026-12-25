      *>--- conformance-case
      *> id: pb7243-validate-resume-next-statement
      *> rules: [GR-14.9.33.4-2, GR-14.9.50.4-3, GR-14.9.49.4-11,
      *>    2014-GR-14.9.46.3-3, FMT-14.9.33.2, 2002-GR-14.8.46.3-3]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12, A.4.14]
      *> source-format: fixed
      *>---
      *> A RESUME AT NEXT STATEMENT in the declarative stage five of
      *> VALIDATE selects transfers control to "an implicit CONTINUE
      *> statement" that "immediately follows the end of the
      *> statement that was executing" (§2023:14.9.33.4 GR2a;
      *> §2023:14.9.50.4 GR3:
      *> "processing resumes at the next implicit VALIDATE statement"),
      *> so the rest of stage five is not done: the later conditions
      *> are not raised and the VALIDATE-STATUS clauses are not
      *> applied (§2023:14.9.50.4 GR6e). A declarative that completes
      *> normally lets the statement go on "as if the exception
      *> condition had not been set to exist" (GR6), and the clauses
      *> are applied. Only the first condition raised selects a
      *> declarative (§2023:14.9.49.4 GR11). (kb/Work PB7243)
      *> Run 1: format and relation, RESUME: ST keeps "-" and the
      *>   last exception status is EC-VALIDATE-FORMAT.
      *> Run 2: format and relation, the declarative completes: ST is
      *>   set to "E" and relation is the last exception status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7243R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SW            PIC X VALUE "R".
       01  REC.
           05  QTY       PIC 99.
           05  TAG       PIC X INVALID WHEN TAG = "X".
       01  ST            PIC X VALIDATE-STATUS "E" WHEN ERROR FOR TAG.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-ANY SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE.
       D-A.
           DISPLAY "  USE " FUNCTION EXCEPTION-STATUS
           IF SW = "R"
               RESUME AT NEXT STATEMENT
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 RESUME AT NEXT STATEMENT"
           MOVE "-" TO ST
           MOVE "XXX" TO REC
           VALIDATE REC
           DISPLAY "  ST " ST ", "
               FUNCTION EXCEPTION-STATUS
           DISPLAY "2 declarative completes"
           MOVE "C" TO SW
           MOVE "-" TO ST
           VALIDATE REC
           DISPLAY "  ST " ST ", "
               FUNCTION EXCEPTION-STATUS
           STOP RUN.
