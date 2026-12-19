      *>--- conformance-case
      *> id: SR-11_6_3-2
      *> rules: [SR-11.6.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.6.3 SR2 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IBASE.
       END INTERFACE IBASE.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IDERIV INHERITS FROM IBASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IBASE.
       END INTERFACE IDERIV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IDERIV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OREF USAGE OBJECT REFERENCE IDERIV.
       PROCEDURE DIVISION.
           SET OREF TO NULL
           IF OREF = NULL
               DISPLAY "INHERITS OK"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           STOP RUN.
       END PROGRAM MAINPROG.
