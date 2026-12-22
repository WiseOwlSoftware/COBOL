      *>--- conformance-case
      *> id: 2014-SR-13_18_62_2-1
      *> rules: [2014-SR-13.18.62.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.62.2 SR1 (VALIDATE-STATUS clause). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL0819 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9.
       01 S PIC 9V9 VALUE 1.5.
       01 M PIC X VALIDATE-STATUS S WHEN ERROR FOR A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           VALIDATE REC
           STOP RUN.
