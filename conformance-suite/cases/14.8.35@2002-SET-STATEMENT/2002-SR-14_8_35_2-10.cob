      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-10
      *> rules: [2002-SR-14.8.35.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR10 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. INT1.
       END INTERFACE INT1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETIF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE INT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 USAGE OBJECT REFERENCE INT1.
       01 R2 USAGE OBJECT REFERENCE INT1.
       PROCEDURE DIVISION.
           SET R2 TO NULL
           SET R1 TO R2
           IF R1 = NULL
               DISPLAY "R1 NULL"
           ELSE
               DISPLAY "R1 NOT NULL"
           END-IF
           SET R1 TO NULL
           IF R1 = R2
               DISPLAY "R1 EQUALS R2"
           ELSE
               DISPLAY "R1 DIFFERS"
           END-IF
           STOP RUN.
       END PROGRAM SETIF.
