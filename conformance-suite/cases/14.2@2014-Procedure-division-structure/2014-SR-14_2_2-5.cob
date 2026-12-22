      *>--- conformance-case
      *> id: 2014-SR-14_2_2-5
      *> rules: [2014-SR-14.2.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.2.2 SR5 (Procedure division structure). A refusal: the
      *> rule forbids line 15 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2648 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 repair-r1
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. Frredef.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS PIC X.
       LINKAGE SECTION.
       01 Z PIC X.
       01 R REDEFINES Z PIC X.
       PROCEDURE DIVISION RETURNING R.
           GOBACK.
       END FUNCTION Frredef.
