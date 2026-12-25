      *>--- conformance-case
      *> id: strong14_size_error_in_a_generate
      *> rules: [GR-14.7.5-p1, 2014-GR-14.7.4-p1, 2002-GR-14.6.4-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.7.5: the size error condition "may occur as a result
      *> of the execution of an ADD, COMPUTE, DIVIDE, GENERATE,
      *> MULTIPLY, and SUBTRACT statement or of the evaluation of an
      *> arithmetic expression"; at §2014:14.7.4 and §2002:14.6.4 the
      *> expression of the SOURCE clause is the latter. The SOURCE of
      *> the detail group divides by an item. It is 1 at the first
      *> GENERATE and zero at the second. A compiler that does not
      *> check the expression of a report item would print AFTER THE
      *> SECOND without the exception-name.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SZGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PR ASSIGN TO "S14SZGE.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD PR REPORT IS RP.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 1.
       REPORT SECTION.
       RD RP PAGE LIMIT 20 LINES.
       01 DE-1 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC 9 SOURCE IS 5 / Z.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PR
           INITIATE RP
           GENERATE DE-1
           DISPLAY "AFTER THE FIRST"
           MOVE 0 TO Z
           GENERATE DE-1
           DISPLAY "AFTER THE SECOND"
           MOVE 1 TO Z
           TERMINATE RP
           CLOSE PR
           STOP RUN.
