      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-12
      *> rules: [2002-GR-13.16.58.3-12, 2014-GR-13.18.60.3-12,
      *>    GR-13.18.60.4-13]
      *> accept: {from: 2002}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.3 GR12 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FS USAGE FLOAT-SHORT.
       01 FL USAGE FLOAT-LONG.
       01 FE USAGE FLOAT-EXTENDED.
       PROCEDURE DIVISION.
           COMPUTE FS = 1 / 3
           MOVE FS TO FL
           IF FL = FS
               DISPLAY "SHORT IN LONG OK"
           ELSE
               DISPLAY "SHORT IN LONG LOST"
           END-IF
           COMPUTE FL = 2 / 3
           MOVE FL TO FE
           IF FE = FL
               DISPLAY "LONG IN EXTENDED OK"
           ELSE
               DISPLAY "LONG IN EXTENDED LOST"
           END-IF
           STOP RUN.
