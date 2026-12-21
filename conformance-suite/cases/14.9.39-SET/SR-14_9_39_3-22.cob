      *>--- conformance-case
      *> id: SR-14_9_39_3-22
      *> rules: [SR-14.9.39.3-22]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR22 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.39.3 SR22) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROTO1 IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM PROTO1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PROTO1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPT TYPEDEF USAGE PROGRAM-POINTER TO PROTO1.
       01 PP1 TYPE PPT.
       01 PP2 TYPE PPT.
       PROCEDURE DIVISION.
           SET PP1 TO NULL
           SET PP2 TO PP1
           IF PP2 = NULL
               DISPLAY "PP2 NULL"
           ELSE
               DISPLAY "PP2 NOT NULL"
           END-IF
           IF PP1 = PP2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
       END PROGRAM MAINP.
