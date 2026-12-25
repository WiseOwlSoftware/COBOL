      *>--- conformance-case
      *> id: condition_of_a_later_argument
      *> rules: [GR-8.4.3.2.4-6, 2014-GR-8.4.2.2.3-6,
      *>    2002-GR-8.4.2.2.3-5]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.4 GR6 a (§2014:8.4.2.2.3 GR6 a, §2002:8.4.2.2.3
      *> GR5 a): "Each argument-1 is evaluated at the beginning of the
      *> evaluation of the function-identifier. If an exception
      *> condition exists, no function is activated".
      *> In the first statement the first argument has a value and the
      *> second divides by zero; in the second statement it is the other
      *> way round. Each time the declarative displays the condition and
      *> resumes after the statement, so R keeps its value 7. In the
      *> third Z is 5: the function is activated and returns 1 + 1.
      *> Fails if ACTIVATED is displayed before the third statement, or
      *> R changes: a compiler that tests for the condition after one
      *> argument alone.
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. M103FNA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9.
       01 B PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING A B RETURNING R.
       MAIN-P.
           DISPLAY "ACTIVATED"
           COMPUTE R = A + B
           GOBACK.
       END FUNCTION M103FNA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103FNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION M103FNA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 0.
       01 R PIC 9 VALUE 7.
       01 R-X PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       D-P.
           DISPLAY "CAUGHT " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE M103FNA (1 5 / Z) TO R
           PERFORM SHOW-R
           MOVE M103FNA (5 / Z 1) TO R
           PERFORM SHOW-R
           MOVE 5 TO Z
           MOVE M103FNA (1 5 / Z) TO R
           PERFORM SHOW-R
           STOP RUN.
       SHOW-R.
           MOVE R TO R-X
           DISPLAY "R=" R-X.
       END PROGRAM M103FNM.
