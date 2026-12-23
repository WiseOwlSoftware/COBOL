      *>--- conformance-case
      *> id: 2002-GR-8_5_3-p7-2
      *> rules: [2002-GR-8.5.3-p7, 2014-GR-8.5.3-p7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3 p7 (Data description and representation). A
      *> refusal: the rule forbids line 25 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL1688 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2002 w3 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSUB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 REC-T TYPEDEF STRONG.
          05 TAG PIC X(4).
          05 AMT PIC +9(5).99 LOCALE SIZE 14.
       01 P TYPE REC-T.
       PROCEDURE DIVISION USING P.
       END PROGRAM LOCSUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM LOCSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T TYPEDEF STRONG.
          05 TAG PIC X(4).
          05 AMT PIC +9(5).99 LOCALE SIZE 12.
       01 R TYPE REC-T.
       PROCEDURE DIVISION.
           MOVE "ABCD" TO TAG OF R
           CALL LOCSUB USING R
           DISPLAY TAG OF R
           STOP RUN.
       END PROGRAM LOCMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T TYPEDEF STRONG.
          05 TAG PIC X(4).
          05 AMT PIC +9(5).99 LOCALE SIZE 14.
       LINKAGE SECTION.
       01 P TYPE REC-T.
       PROCEDURE DIVISION USING P.
           DISPLAY TAG OF P
           MOVE "WXYZ" TO TAG OF P
           GOBACK.
       END PROGRAM LOCSUB.
