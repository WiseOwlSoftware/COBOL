      *>--- conformance-case
      *> id: GR-8_8_4_2_1-10
      *> rules: [GR-8.8.4.2.1-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.1 GR10 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OR-A USAGE OBJECT REFERENCE.
       01 OR-B USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET OR-A TO NULL
           SET OR-B TO NULL
           IF OR-A = OR-B
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF OR-A = NULL
               DISPLAY "A IS NULL"
           ELSE
               DISPLAY "A NOT NULL"
           END-IF
           IF OR-B NOT = OR-A
               DISPLAY "DIFFERENT"
           ELSE
               DISPLAY "SAME"
           END-IF
           STOP RUN.
