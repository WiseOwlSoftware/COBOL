      *>--- conformance-case
      *> id: 2014-SR-14_9_46_2-3-legal
      *> rules: [2014-SR-14.9.46.2-3]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.46.2 SR3 (VALIDATE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OTHER-R.
           05  Z PIC 9.
       01  REC.
           05  A PIC 9.
           05  M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR Z.
       PROCEDURE DIVISION.
       M1.
           MOVE 1 TO A Z
           MOVE "-" TO M
           VALIDATE REC
           VALIDATE OTHER-R
           DISPLAY "[" M "]"
           STOP RUN.
