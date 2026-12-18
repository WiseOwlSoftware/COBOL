      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-14
      *> rules: [2002-SR-14.8.35.2-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR14 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R1 USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 R2 USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
           SET R1 TO SELF
           SET R2 TO R1
           IF R2 = SELF
               DISPLAY "R2 IS SELF"
           ELSE
               DISPLAY "R2 NOT SELF"
           END-IF
           SET R1 TO NULL
           IF R1 = NULL
               DISPLAY "R1 IS NULL"
           ELSE
               DISPLAY "R1 NOT NULL"
           END-IF
           EXIT METHOD.
       END METHOD M.
       END OBJECT.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE C.
       PROCEDURE DIVISION.
           INVOKE C "NEW" RETURNING O
           INVOKE O "M"
           STOP RUN.
       END PROGRAM MAINP.
