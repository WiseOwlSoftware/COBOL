      *>--- conformance-case
      *> id: SR-14_9_42_3-1
      *> rules: [SR-14.9.42.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.42.3 SR1 (STOP statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPLAST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAG-X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FLAG-X = 2
               DISPLAY "X"
               STOP RUN
           END-IF
           DISPLAY "B"
           IF FLAG-X = 1
               DISPLAY "C"
               STOP RUN
           END-IF
           DISPLAY "D".
