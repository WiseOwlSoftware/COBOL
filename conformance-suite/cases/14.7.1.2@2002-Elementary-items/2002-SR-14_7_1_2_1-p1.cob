      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_1-p1
      *> rules: [2002-SR-14.7.1.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.1 p1 (Elementary items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET WS-REF TO NULL
           CALL "SUBPRG" USING BY REFERENCE WS-REF
           IF WS-REF = NULL
               DISPLAY "MAIN STILL NULL"
           ELSE
               DISPLAY "MAIN NOT NULL"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPRG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-REF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING LS-REF.
           IF LS-REF = NULL
               DISPLAY "SUB GOT NULL"
           ELSE
               DISPLAY "SUB GOT OBJECT"
           END-IF
           EXIT PROGRAM.
       END PROGRAM SUBPRG.
       END PROGRAM MAINPRG.
