      *>--- conformance-case
      *> id: 2002-SR-14_7_1-p1-2
      *> rules: [2002-SR-14.7.1-p1, 2014-SR-14.8.1-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1 p1 (Conformance for parameters and returning
      *> items). A refusal: the rule forbids line 7 of the program
      *> below, and WiseOwl refuses it at 2002 with COBOL1684 there; a
      *> compiler that accepts it fails. Placed from written and run by
      *> inventory-2002 w1 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           CALL "SUBP" AS NESTED USING A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       01 Y PIC X(3).
       PROCEDURE DIVISION USING X Y.
           DISPLAY X
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
