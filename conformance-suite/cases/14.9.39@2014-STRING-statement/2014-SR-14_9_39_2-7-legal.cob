      *>--- conformance-case
      *> id: 2014-SR-14_9_39_2-7-legal
      *> rules: [2014-SR-14.9.39.2-7]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.39.2 SR7 (STRING statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r42 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:14.9.39.2 SR7. The control: identifier-4 is an
      *> elementary numeric integer item of sufficient size, and the
      *> STRING statement stores AB and leaves the pointer at 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S063C7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(10).
       01 P PIC 99 VALUE 1.
       01 P-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO R
           STRING "AB" DELIMITED BY SIZE INTO R WITH POINTER P
           MOVE P TO P-E
           DISPLAY "[" R "] " P-E
           STOP RUN.
