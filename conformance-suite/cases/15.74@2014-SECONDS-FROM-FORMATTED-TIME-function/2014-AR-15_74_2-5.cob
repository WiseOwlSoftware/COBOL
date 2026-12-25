      *>--- conformance-case
      *> id: 2014-AR-15_74_2-5
      *> rules: [2014-AR-15.74.2-5, 2014-AR-15.74.2-2,
      *>    2014-AR-15.74.2-4,
      *>    AR-15.79.3-5, AR-15.79.3-2]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:15.74.2 AR5 (SECONDS-FROM-FORMATTED-TIME function). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AR5SFFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(15).
       01  B PIC X(20).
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
           MOVE "20230228T120000" TO A PERFORM P-A.
           MOVE "20230229T120000" TO A PERFORM P-A.
           MOVE "20230228T240000" TO A PERFORM P-A.
           MOVE "20230228T126000" TO A PERFORM P-A.
           MOVE "20230228T120060" TO A PERFORM P-A.
           MOVE "20230228 120000" TO A PERFORM P-A.
           MOVE "2024-02-29T23:59:59Z" TO B PERFORM P-B.
           MOVE "2024-02-29T23:59:59 " TO B PERFORM P-B.
           MOVE "2024-02-29T23.59.59Z" TO B PERFORM P-B.
           STOP RUN.
       P-A.
           MOVE "VALID" TO V.
           COMPUTE R = FUNCTION
               SECONDS-FROM-FORMATTED-TIME (
               "YYYYMMDDThhmmss" A).
           DISPLAY A " " V.
       P-B.
           MOVE "VALID" TO V.
           COMPUTE R = FUNCTION
               SECONDS-FROM-FORMATTED-TIME (
               "YYYY-MM-DDThh:mm:ssZ" B).
           DISPLAY B " " V.
