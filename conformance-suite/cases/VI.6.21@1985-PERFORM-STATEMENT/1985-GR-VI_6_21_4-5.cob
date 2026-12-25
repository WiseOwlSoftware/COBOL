      *>--- conformance-case
      *> id: 1985-GR-VI_6_21_4-5
      *> rules: [1985-GR-VI.6.21.4-5, 1985-GR-VI.6.21.4-7]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.4 GR5 (THE PERFORM STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INLINE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  I PIC 9 VALUE 0.
       01  I-E PIC X.
       PROCEDURE DIVISION.
       P1.
           PERFORM 2 TIMES
               ADD 1 TO I
               MOVE I TO I-E
               DISPLAY "IN " I-E
           END-PERFORM
           MOVE I TO I-E
           DISPLAY "OUT " I-E
           STOP RUN.
