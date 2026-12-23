      *>--- conformance-case
      *> id: 2014-SR-14_9_5_2-2
      *> rules: [2014-SR-14.9.5.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.5.2 SR2 (CANCEL statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S50NAT.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S50NSUB"
           CALL "S50NSUB"
           CANCEL N"S50NSUB"
           CALL "S50NSUB"
           STOP RUN.
       END PROGRAM S50NAT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S50NSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 NX PIC X.
       PROCEDURE DIVISION.
       SUB-P.
           ADD 1 TO N
           MOVE N TO NX
           DISPLAY "N=" NX
           GOBACK.
       END PROGRAM S50NSUB.
