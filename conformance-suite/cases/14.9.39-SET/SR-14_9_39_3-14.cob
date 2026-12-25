      *>--- conformance-case
      *> id: SR-14_9_39_3-14
      *> rules: [SR-14.9.39.3-14, 2014-SR-14.9.35.2-14,
      *>    2014-SR-13.18.60.2-16, SR-13.18.60.3-16]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR14 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R1 USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       01 R2 USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       01 R3 USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION.
           SET R1 TO SELF
           IF R1 = SELF
              DISPLAY "SELF-OK"
           ELSE
              DISPLAY "SELF-BAD"
           END-IF
           SET R2 TO R1
           IF R2 = R1
              DISPLAY "COPY-OK"
           ELSE
              DISPLAY "COPY-BAD"
           END-IF
           SET R3 TO R1
           SET R3 TO NULL
           IF R3 = NULL
              DISPLAY "NULL-OK"
           ELSE
              DISPLAY "NULL-BAD"
           END-IF
           .
       END METHOD M1.
       END FACTORY.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1.
       PROCEDURE DIVISION.
           INVOKE C1 "M1"
           STOP RUN.
       END PROGRAM MAINP.
