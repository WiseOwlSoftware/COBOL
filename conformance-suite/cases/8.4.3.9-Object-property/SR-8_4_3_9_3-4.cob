      *>--- conformance-case
      *> id: SR-8_4_3_9_3-4
      *> rules: [SR-8.4.3.9.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.9.3 SR4 (Object property). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.9.3 SR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PROPCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PVAL PIC 9(3) PROPERTY.
       PROCEDURE DIVISION.
       END FACTORY.
       END CLASS PROPCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PROPCLS
           PROPERTY PVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(3).
       01  W-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 42 TO PVAL OF PROPCLS
           MOVE PVAL OF PROPCLS TO W
           MOVE W TO W-E
           DISPLAY W-E
           MOVE 7 TO PVAL OF PROPCLS
           MOVE PVAL OF PROPCLS TO W
           MOVE W TO W-E
           DISPLAY W-E
           STOP RUN.
       END PROGRAM MAINPROG.
