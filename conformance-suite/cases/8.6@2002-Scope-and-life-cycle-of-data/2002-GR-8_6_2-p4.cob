      *>--- conformance-case
      *> id: 2002-GR-8_6_2-p4
      *> rules: [2002-GR-8.6.2-p4, 2014-GR-8.6.2-p1, 2014-GR-8.6.2-p4, 2014-GR-12.4.4.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.6.2 p4 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> IF1 is internal: each program has its own connector and record,
      *> so the called program's BBB leaves IR as AAA. XF is external:
      *> its record and the item XV under it are one for the run unit,
      *> so XV becomes BBB. A record is used while its file is open:
      *> §2002:9.1.2: "The record area is made accessible to the
      *> runtime element at the completion of a successfully executed
      *> OPEN statement."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "IF1DAT".
           SELECT XF ASSIGN TO "XFDAT".
       DATA DIVISION.
       FILE SECTION.
       FD  IF1.
       01  IR PIC X(3).
       FD  XF IS EXTERNAL.
       01  XR.
           05 XV PIC X(3).
       PROCEDURE DIVISION.
           OPEN OUTPUT IF1 XF
           MOVE "AAA" TO IR
           MOVE "AAA" TO XV
           CALL "INNERP"
           DISPLAY IR
           DISPLAY XV
           CLOSE IF1 XF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "IF1DAT2".
           SELECT XF ASSIGN TO "XFDAT".
       DATA DIVISION.
       FILE SECTION.
       FD  IF1.
       01  IR PIC X(3).
       FD  XF IS EXTERNAL.
       01  XR.
           05 XV PIC X(3).
       PROCEDURE DIVISION.
           OPEN OUTPUT IF1
           MOVE "BBB" TO IR
           MOVE "BBB" TO XV
           CLOSE IF1
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
