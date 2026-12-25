      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-L3_5
      *> rules: [2002-SR-14.7.2.2-L3.5, 2014-SR-14.8.2.2-p2,
      *>    2014-SR-14.8.2.2-L3.5, 2014-GR-13.18.2.3-1,
      *>    2002-GR-13.16.2.3-1, 2014-SR-13.18.2.2-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.7.2.2 SRL3.5 (Returning items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
           IF FUNCTION LENGTH(R) = 5
               DISPLAY "LEN5"
           ELSE
               DISPLAY "LENBAD"
           END-IF
           MOVE "HELLO WORLD" TO R
           GOBACK.
       END METHOD GETIT.
       END FACTORY.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5).
       PROCEDURE DIVISION.
           INVOKE C1 "GETIT" RETURNING X
           DISPLAY "[" X "]"
           STOP RUN.
       END PROGRAM MAINP.
