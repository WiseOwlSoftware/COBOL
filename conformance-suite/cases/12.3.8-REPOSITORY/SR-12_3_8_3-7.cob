      *>--- conformance-case
      *> id: SR-12_3_8_3-7
      *> rules: [SR-12.3.8.3-7, 2014-SR-11.6.2-4, FMT-12.3.8.2,
      *>    SR-11.6.3-4]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR7 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:12.3.8.3 SR7) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I2
           INTERFACE IGEN
           INTERFACE IEXP EXPANDS IGEN USING I2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OREF USAGE OBJECT REFERENCE IEXP.
       PROCEDURE DIVISION.
           IF OREF = NULL
               DISPLAY "NULL-OK"
           ELSE
               DISPLAY "NOT-NULL"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2.
       END INTERFACE I2.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IGEN USING P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE P1.
       END INTERFACE IGEN.
