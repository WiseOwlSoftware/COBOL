      *>--- conformance-case
      *> id: 2002-GR-13_16_1_3-2
      *> rules: [2002-GR-13.16.1.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.1.3 GR2 (ALIGNED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC 1 USAGE BIT ALIGNED OCCURS 3 TIMES.
       PROCEDURE DIVISION.
           IF FUNCTION BYTE-LENGTH (T) = 3
               DISPLAY "ALIGNED EACH OCCURRENCE"
           ELSE
               DISPLAY "ALIGNED NOT PER OCCURRENCE"
           END-IF
           STOP RUN.
