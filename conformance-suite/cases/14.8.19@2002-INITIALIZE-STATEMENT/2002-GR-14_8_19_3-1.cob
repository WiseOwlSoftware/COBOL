      *>--- conformance-case
      *> id: 2002-GR-14_8_19_3-1
      *> rules: [2002-GR-14.8.19.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.19.3 GR1 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NG GROUP-USAGE NATIONAL.
           05  N1 PIC N(3).
           05  N2 PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N"ABC" TO N1
           MOVE 123 TO N2
           INITIALIZE NG
           IF N1 = SPACES
              DISPLAY "N1 SPACES"
           ELSE
              DISPLAY "N1 NOT SPACES"
           END-IF
           IF N2 = ZERO
              DISPLAY "N2 ZERO"
           ELSE
              DISPLAY "N2 NOT ZERO"
           END-IF
           STOP RUN.
