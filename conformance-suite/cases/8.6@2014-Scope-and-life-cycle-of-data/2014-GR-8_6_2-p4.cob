      *>--- conformance-case
      *> id: 2014-GR-8_6_2-p4
      *> rules: [2014-GR-8.6.2-p4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.6.2 p4 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r29 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Not portable: SR-A is used outside the input and the output
      *> procedure of a SORT, where no rule makes the record area of a
      *> sort file available. IR is used while IF1 is open.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "IF1DAT".
           SELECT SW ASSIGN TO "SWDAT".
       DATA DIVISION.
       FILE SECTION.
       FD  IF1.
       01  IR.
           05 IR-A PIC X(3).
           05 IR-B PIC X(3).
       SD  SW.
       01  SR.
           05 SR-A PIC X(3).
       PROCEDURE DIVISION.
           OPEN OUTPUT IF1
           MOVE "AAA" TO IR-A
           MOVE "AAA" TO IR-B
           MOVE "AAA" TO SR-A
           CALL "INNERP"
           DISPLAY IR-A
           DISPLAY IR-B
           DISPLAY SR-A
           CLOSE IF1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "IF1DAT2".
           SELECT SW ASSIGN TO "SWDAT".
       DATA DIVISION.
       FILE SECTION.
       FD  IF1.
       01  IR.
           05 IR-A PIC X(3).
           05 IR-B PIC X(3).
       SD  SW.
       01  SR.
           05 SR-A PIC X(3).
       PROCEDURE DIVISION.
           OPEN OUTPUT IF1
           MOVE "BBB" TO IR-A
           MOVE "BBB" TO IR-B
           MOVE "BBB" TO SR-A
           CLOSE IF1
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
