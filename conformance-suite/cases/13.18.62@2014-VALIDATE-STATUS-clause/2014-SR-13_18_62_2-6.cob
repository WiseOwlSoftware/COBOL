      *>--- conformance-case
      *> id: 2014-SR-13_18_62_2-6
      *> rules: [2014-SR-13.18.62.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.62.2 SR6 (VALIDATE-STATUS clause). A refusal: the
      *> rule forbids line 9 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL9097 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VS6O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 A PIC 9.
          05 P USAGE OBJECT REFERENCE.
       01 REC TYPE T.
       01 M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR P OF REC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           VALIDATE REC
           STOP RUN.
