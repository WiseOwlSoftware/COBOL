      *>--- conformance-case
      *> id: 2014-AR-15_74_2-4
      *> rules: [2014-AR-15.74.2-4]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.74.2 AR4 (SECONDS-FROM-FORMATTED-TIME function). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:15.74.2 AR4: with a time format as argument-1, the
      *> content of argument-2 shall be a time in that format; other
      *> content sets EC-ARGUMENT-FUNCTION.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SF4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(8).
       01 B PIC X(9).
       01 R PIC 9(6).
       01 V PIC X(7).
       PROCEDURE DIVISION.
       DECLARATIVES.
       BAD SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       BAD-P.
           MOVE "INVALID" TO V.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "12:34:56" TO A PERFORM P-A.
           MOVE "24:00:00" TO A PERFORM P-A.
           MOVE "12:60:00" TO A PERFORM P-A.
           MOVE "12:00:60" TO A PERFORM P-A.
           MOVE "12-34-56" TO A PERFORM P-A.
           MOVE "123456  " TO A PERFORM P-A.
           MOVE "12:34:56Z" TO B PERFORM P-B.
           MOVE "12:34:56 " TO B PERFORM P-B.
           STOP RUN.
       P-A.
           MOVE "VALID" TO V.
           COMPUTE R = FUNCTION
               SECONDS-FROM-FORMATTED-TIME("hh:mm:ss" A).
           DISPLAY A " " V.
       P-B.
           MOVE "VALID" TO V.
           COMPUTE R = FUNCTION
               SECONDS-FROM-FORMATTED-TIME("hh:mm:ssZ" B).
           DISPLAY B " " V.
