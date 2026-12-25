      *>--- conformance-case
      *> id: GR-8_4_3_7_4-1
      *> rules: [GR-8.4.3.7.4-1, GR-9.3.2-p1, 2014-GR-8.4.2.7.3-1,
      *>    2014-GR-9.3.2-p1, 2002-GR-8.4.2.7.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.7.4 GR1 (NULL object reference). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NULLREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OR1 USAGE OBJECT REFERENCE.
       01 OR2 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET OR1 TO NULL
           SET OR2 TO OR1
           IF OR1 = NULL
               DISPLAY "OR1 IS NULL"
           ELSE
               DISPLAY "OR1 IS NOT NULL"
           END-IF
           IF OR2 = NULL
               DISPLAY "OR2 IS NULL"
           ELSE
               DISPLAY "OR2 IS NOT NULL"
           END-IF
           IF OR1 NOT = NULL
               DISPLAY "NULL MISMATCH"
           ELSE
               DISPLAY "NULL MATCH"
           END-IF
           STOP RUN.
