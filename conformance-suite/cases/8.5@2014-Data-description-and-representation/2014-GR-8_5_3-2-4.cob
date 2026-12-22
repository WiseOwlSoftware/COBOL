      *>--- conformance-case
      *> id: 2014-GR-8_5_3-2-4
      *> rules: [2014-GR-8.5.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.5.3 GR2 (Data description and representation). A
      *> refusal: the rule forbids line 27 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL1688 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 r7 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDS IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AMT-T TYPEDEF STRONG.
          05 AMT PIC 9,999.
       01 P TYPE AMT-T.
       PROCEDURE DIVISION USING P.
       END PROGRAM CDS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM CDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T TYPEDEF STRONG.
          05 AMT PIC 9,999.
       01 A TYPE AMT-T.
       PROCEDURE DIVISION.
           MOVE 1234 TO AMT OF A
           CALL CDS USING A
           STOP RUN.
       END PROGRAM CDM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T TYPEDEF STRONG.
          05 AMT PIC 9,999.
       LINKAGE SECTION.
       01 P TYPE AMT-T.
       PROCEDURE DIVISION USING P.
           DISPLAY "[" AMT OF P "]"
           GOBACK.
       END PROGRAM CDS.
