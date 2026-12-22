      *>--- conformance-case
      *> id: 2014-GR-8_5_3-p6-6
      *> rules: [2014-GR-8.5.3-p6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.5.3 p6 (Data description and representation). A
      *> refusal: the rule forbids line 10 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL1688 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 repair-r2 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 A PIC 9(2) USAGE DISPLAY.
       01 X TYPE T.
       PROCEDURE DIVISION.
       M.
           CALL "S" AS NESTED USING X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 A PIC 9(2) USAGE PACKED-DECIMAL.
       LINKAGE SECTION.
       01 P TYPE T.
       PROCEDURE DIVISION USING P.
           DISPLAY "IN"
           GOBACK.
       END PROGRAM S.
       END PROGRAM EQ.
