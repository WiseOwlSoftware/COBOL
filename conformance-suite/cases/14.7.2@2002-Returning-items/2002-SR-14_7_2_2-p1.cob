      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-p1
      *> rules: [2002-SR-14.7.2.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.2 p1 (Returning items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MYREF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           CALL "SUBP" RETURNING MYREF
           IF MYREF = NULL
               DISPLAY "NULL RETURNED"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RET USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING RET.
           SET RET TO NULL
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
