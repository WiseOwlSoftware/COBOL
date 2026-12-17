      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_2-p1
      *> rules: [2002-GR-9.3.7.1.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.7.1.2 p1 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       END METHOD M1.
       END INTERFACE I1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONFTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 USAGE OBJECT REFERENCE I1.
       01 R2 USAGE OBJECT REFERENCE I1.
       PROCEDURE DIVISION.
           SET R1 TO R2
           IF R1 = NULL
               DISPLAY "SAME INTERFACE CONFORMS"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           STOP RUN.
       END PROGRAM CONFTST.
