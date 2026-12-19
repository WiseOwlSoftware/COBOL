      *>--- conformance-case
      *> id: FMT-11_6_2
      *> rules: [FMT-11.6.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.6.2 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * Interface Shape, then a program that references it.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. Shape.
       PROCEDURE DIVISION.
       METHOD-ID. GetName.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC X(10).
       PROCEDURE DIVISION RETURNING N.
       END METHOD GetName.
       END INTERFACE Shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE Shape.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE Shape.
       PROCEDURE DIVISION.
           SET S TO NULL
           IF S = NULL
               DISPLAY "NULL REF"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           DISPLAY "INTERFACE OK"
           STOP RUN.
       END PROGRAM MAINPROG.
