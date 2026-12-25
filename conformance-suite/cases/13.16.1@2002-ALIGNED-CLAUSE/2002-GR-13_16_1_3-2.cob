      *>--- conformance-case
      *> id: 2002-GR-13_16_1_3-2
      *> rules: [GR-13.18.1.4-2, 2002-GR-13.16.1.3-2,
      *>    2014-GR-13.18.1.3-2, 2014-GR-13.18.1.3-1, GR-13.18.1.4-1,
      *>    2002-GR-13.16.1.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.1.3 GR2 (ALIGNED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.1.4 GR2. Fails if ALIGNED acts on the first
      *> occurrence only.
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
