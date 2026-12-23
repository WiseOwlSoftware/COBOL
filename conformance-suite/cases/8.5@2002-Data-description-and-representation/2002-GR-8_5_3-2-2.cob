      *>--- conformance-case
      *> id: 2002-GR-8_5_3-2-2
      *> rules: [2002-GR-8.5.3-2, 2014-GR-8.5.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3 GR2 (Data description and representation). A
      *> refusal: the rule forbids line 29 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL1688 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2002 w3 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPSUB IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "$".
       DATA DIVISION.
       LINKAGE SECTION.
       01 AMT-T TYPEDEF STRONG.
          05 AMT PIC 9.99.
       01 P TYPE AMT-T.
       PROCEDURE DIVISION USING P.
       END PROGRAM DPSUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           PROGRAM DPSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T TYPEDEF STRONG.
          05 AMT PIC 9.99.
       01 A TYPE AMT-T.
       PROCEDURE DIVISION.
           MOVE 123 TO AMT OF A
           CALL DPSUB USING A
           DISPLAY AMT OF A
           STOP RUN.
       END PROGRAM DPMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPSUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "$".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T TYPEDEF STRONG.
          05 AMT PIC 9.99.
       LINKAGE SECTION.
       01 P TYPE AMT-T.
       PROCEDURE DIVISION USING P.
           DISPLAY AMT OF P
           GOBACK.
       END PROGRAM DPSUB.
