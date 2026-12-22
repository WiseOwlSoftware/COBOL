      *>--- conformance-case
      *> id: 2014-GR-8_5_3-2-5
      *> rules: [2014-GR-8.5.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.5.3 GR2 (Data description and representation). A
      *> refusal: the rule forbids line 25 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL1688 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 r7 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSS IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AMT-T TYPEDEF STRONG.
          05 AMT PIC 9,999.
       01 P TYPE AMT-T.
       PROCEDURE DIVISION USING P.
       END PROGRAM CSS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           PROGRAM CSS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T TYPEDEF STRONG.
          05 AMT PIC 9,999.
       01 A TYPE AMT-T.
       PROCEDURE DIVISION.
           MOVE 1234 TO AMT OF A
           CALL CSS USING A
           STOP RUN.
       END PROGRAM CSM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T TYPEDEF STRONG.
          05 AMT PIC 9,999.
       LINKAGE SECTION.
       01 P TYPE AMT-T.
       PROCEDURE DIVISION USING P.
           DISPLAY "[" AMT OF P "]"
           GOBACK.
       END PROGRAM CSS.
