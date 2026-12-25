      *>--- conformance-case
      *> id: 2002-RV-15_22-p2
      *> rules: [2002-RV-15.22-p2, 2014-RV-15.6-T22.18,
      *>    2002-RV-15.5-T22.17]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.22 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4).
       01  X-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE X = FUNCTION E * 1000
           MOVE X TO X-E
           DISPLAY X-E
           IF FUNCTION E > 2.7 AND FUNCTION E < 2.8
               DISPLAY "NUMERIC"
           END-IF
           STOP RUN.
