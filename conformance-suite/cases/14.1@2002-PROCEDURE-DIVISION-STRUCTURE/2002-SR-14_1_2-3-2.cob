      *>--- conformance-case
      *> id: 2002-SR-14_1_2-3-2
      *> rules: [2002-SR-14.1.2-3, 2014-SR-14.2.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.2 SR3 (Procedure division structure). A refusal: the
      *> rule forbids line 6 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1507 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:14.1.2 SR3: "The RETURNING phrase shall be specified in
      *> a function definition and in a function prototype
      *> definition." The function definition NORET has none: refused
      *> (COBOL1507). Conforming control: 2002-SR-14_1_2-3.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. NORET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN PIC 9(4).
       PROCEDURE DIVISION USING ARG-IN.
           DISPLAY ARG-IN
           GOBACK.
       END FUNCTION NORET.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           DISPLAY "X"
           STOP RUN.
       END PROGRAM MAINPROG.
