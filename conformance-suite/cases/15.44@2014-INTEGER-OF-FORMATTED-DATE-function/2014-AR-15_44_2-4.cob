      *>--- conformance-case
      *> id: 2014-AR-15_44_2-4
      *> rules: [2014-AR-15.44.2-4, 2014-AR-15.44.2-2, AR-15.48.3-4,
      *>    AR-15.48.3-2]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:15.44.2 AR4 (INTEGER-OF-FORMATTED-DATE function). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AR4IOFD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(8).
       01  B PIC X(10).
       01  C PIC X(7).
       01  F PIC X(8).
       01  R PIC 9(7)V99.
       01  V PIC X(7).
       PROCEDURE DIVISION.
       DECLARATIVES.
       BAD SECTION.
           USE AFTER EC EC-ARGUMENT-FUNCTION.
       BAD-P.
           MOVE "INVALID" TO V.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "20230228" TO A PERFORM P-A.
           MOVE "20230229" TO A PERFORM P-A.
           MOVE "20231301" TO A PERFORM P-A.
           MOVE "2023-228" TO A PERFORM P-A.
           MOVE "16001231" TO A PERFORM P-A.
           MOVE "2024-02-29" TO B PERFORM P-B.
           MOVE "2024/02/29" TO B PERFORM P-B.
           MOVE "2024366" TO C PERFORM P-C.
           MOVE "2023366" TO C PERFORM P-C.
           MOVE "2020W537" TO F PERFORM P-F.
           MOVE "2023W531" TO F PERFORM P-F.
           MOVE "2023W018" TO F PERFORM P-F.
           STOP RUN.
       P-A.
           MOVE "VALID" TO V.
           COMPUTE R = FUNCTION
               INTEGER-OF-FORMATTED-DATE (
               "YYYYMMDD" A).
           DISPLAY A " " V.
       P-B.
           MOVE "VALID" TO V.
           COMPUTE R = FUNCTION
               INTEGER-OF-FORMATTED-DATE (
               "YYYY-MM-DD" B).
           DISPLAY B " " V.
       P-C.
           MOVE "VALID" TO V.
           COMPUTE R = FUNCTION
               INTEGER-OF-FORMATTED-DATE (
               "YYYYDDD" C).
           DISPLAY C " " V.
       P-F.
           MOVE "VALID" TO V.
           COMPUTE R = FUNCTION
               INTEGER-OF-FORMATTED-DATE (
               "YYYYWwwD" F).
           DISPLAY F " " V.
