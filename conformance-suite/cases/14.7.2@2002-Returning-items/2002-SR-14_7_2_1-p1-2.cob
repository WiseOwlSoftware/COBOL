      *>--- conformance-case
      *> id: 2002-SR-14_7_2_1-p1-2
      *> rules: [2002-SR-14.7.2.1-p1, 2014-SR-14.8.2.1-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.1 p1 (Returning items). A refusal: the rule
      *> forbids line 22 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1736 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-RET.
           05 LS-X PIC X(4).
           05 LS-Y PIC X(2).
       PROCEDURE DIVISION RETURNING LS-RET.
       END PROGRAM SUBP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RES.
           05 WS-A PIC X(3).
           05 WS-B PIC X(2).
       PROCEDURE DIVISION.
           CALL SUBP RETURNING WS-RES
           STOP RUN.
       END PROGRAM MAINP.
