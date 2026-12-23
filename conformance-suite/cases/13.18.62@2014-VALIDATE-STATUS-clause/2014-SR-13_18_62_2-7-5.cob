      *>--- conformance-case
      *> id: 2014-SR-13_18_62_2-7-5
      *> rules: [2014-SR-13.18.62.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.62.2 SR7 (VALIDATE-STATUS clause). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL9097 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSODOB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 REC.
          05 T PIC 9 OCCURS 1 TO 3 DEPENDING ON N.
       01 S.
          05 M PIC X OCCURS 2
               VALIDATE-STATUS "E" WHEN ERROR FOR T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           VALIDATE REC
           STOP RUN.
