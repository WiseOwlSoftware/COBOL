      *>--- conformance-case
      *> id: SR-14_9_14_3-8
      *> rules: [SR-14.9.14.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.14.3 SR8 (EXIT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITPRF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 99 VALUE 0.
       01 S PIC 99 VALUE 0.
       01  S-E PIC Z9.
       01  I-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               IF I = 2
                   EXIT PERFORM CYCLE
               END-IF
               IF I = 4
                   EXIT PERFORM
               END-IF
               ADD I TO S
           END-PERFORM
           MOVE S TO S-E
           DISPLAY S-E
           MOVE I TO I-E
           DISPLAY I-E
           STOP RUN.
