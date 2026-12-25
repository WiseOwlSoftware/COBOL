      *>--- conformance-case
      *> id: SR-8_4_3_7_3-2
      *> rules: [SR-8.4.3.7.3-2, 2014-FMT-14.9.35.1,
      *>    2014-SR-8.4.2.7.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.7.3 SR2 (NULL object reference). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.8.4.2.15) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C1.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NULLREF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE C1.
       PROCEDURE DIVISION.
           SET OBJ TO NULL
           IF OBJ = NULL
              DISPLAY "TYPED NULL"
           ELSE
              DISPLAY "NOT NULL"
           END-IF
           STOP RUN.
       END PROGRAM NULLREF.
