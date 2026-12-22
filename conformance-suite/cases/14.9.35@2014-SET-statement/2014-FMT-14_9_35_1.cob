      *>--- conformance-case
      *> id: 2014-FMT-14_9_35_1
      *> rules: [2014-FMT-14.9.35.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.1 (SET statement). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF088.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(4) VALUE "abcd".
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 B1 PIC X BASED.
       01 B2 PIC X BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P1 P2 TO ADDRESS OF T
           SET P1 P2 UP BY 2
           SET ADDRESS B1 TO P1
           SET ADDRESS OF B2 TO P2
           DISPLAY B1 B2
           SET P1 P2 DOWN BY 1
           SET ADDRESS OF B1 TO P1
           SET ADDRESS OF B2 TO P2
           DISPLAY B1 B2
           STOP RUN.
