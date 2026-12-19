      *>--- conformance-case
      *> id: SR-14_9_39_3-20
      *> rules: [SR-14.9.39.3-20]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR20 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PROTOFN AS "PROTOFN" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9.
       PROCEDURE DIVISION RETURNING RES.
       END FUNCTION PROTOFN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETFPTR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PROTOFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP1 USAGE FUNCTION-POINTER TO PROTOFN.
       01 FP2 USAGE FUNCTION-POINTER TO PROTOFN.
       PROCEDURE DIVISION.
           SET FP1 TO NULL
           IF FP1 = NULL
               DISPLAY "FP1 NULL"
           ELSE
               DISPLAY "FP1 NOT NULL"
           END-IF
           SET FP2 TO FP1
           IF FP2 = NULL
               DISPLAY "FP2 NULL"
           ELSE
               DISPLAY "FP2 NOT NULL"
           END-IF
           IF FP1 = FP2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
       END PROGRAM SETFPTR.
