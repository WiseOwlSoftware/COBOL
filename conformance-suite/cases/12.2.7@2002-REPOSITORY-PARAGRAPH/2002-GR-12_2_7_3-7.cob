      *>--- conformance-case
      *> id: 2002-GR-12_2_7_3-7
      *> rules: [2002-GR-12.2.7.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.7.3 GR7 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       PROCEDURE DIVISION.
       END INTERFACE I1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 USAGE OBJECT REFERENCE I1.
       01 R2 USAGE OBJECT REFERENCE I1.
       PROCEDURE DIVISION.
           SET R1 TO NULL
           SET R2 TO R1
           IF R1 = NULL
               DISPLAY "R1 NULL"
           ELSE
               DISPLAY "R1 NOT NULL"
           END-IF
           IF R2 = R1
               DISPLAY "R2 EQUALS R1"
           ELSE
               DISPLAY "R2 DIFFERS"
           END-IF
           STOP RUN.
       END PROGRAM P1.
