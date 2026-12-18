      *>--- conformance-case
      *> id: 2002-FMT-15_13_1-legal
      *> rules: [2002-FMT-15.13.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.13.1 (CHAR function). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS ASC-SEQ.
       SPECIAL-NAMES.
           ALPHABET ASC-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION CHAR(66) TO WS-C
           DISPLAY WS-C
           DISPLAY FUNCTION CHAR(98)
           DISPLAY FUNCTION CHAR(49)
           DISPLAY FUNCTION CHAR(67) FUNCTION CHAR(80)
               FUNCTION CHAR(98)
           STOP RUN.
