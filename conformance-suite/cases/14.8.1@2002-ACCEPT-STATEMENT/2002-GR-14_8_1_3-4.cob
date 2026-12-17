      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-4
      *> rules: [2002-GR-14.8.1.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.3 GR4 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N            PIC 9 VALUE 0.
       01  G.
           05  E        PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
           MOVE 5 TO N
           MOVE ALL "Z" TO G
           MOVE 0 TO N
           ACCEPT G
           MOVE 5 TO N
           DISPLAY "G=" G
           STOP RUN.
