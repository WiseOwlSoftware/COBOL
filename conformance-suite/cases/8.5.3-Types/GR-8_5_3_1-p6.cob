      *>--- conformance-case
      *> id: GR-8_5_3_1-p6
      *> rules: [GR-8.5.3.1-p6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.3.1 (Types). A refusal: the rule forbids line 25 of
      *> the program below, and WiseOwl refuses it at 2023 with
      *> COBOL1688 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2023 new-04 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> refused on the CALL: JUSTIFIED differs (§2023:8.5.3.1), COBOL1688
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQSUB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T1 TYPEDEF STRONG.
           05 F PIC X(3) JUSTIFIED.
           05 N PIC 9(3).
       01 L TYPE T1.
       PROCEDURE DIVISION USING L.
       END PROGRAM EQSUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM EQSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF STRONG.
           05 F PIC X(3).
           05 N PIC 9(3).
       01 A TYPE T1.
       PROCEDURE DIVISION.
           CALL "EQSUB" AS EQSUB USING A
           DISPLAY "CONFORMS"
           STOP RUN.
       END PROGRAM EQMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQSUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T1 TYPEDEF STRONG.
           05 F PIC X(3) JUSTIFIED.
           05 N PIC 9(3).
       01 L TYPE T1.
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM EQSUB.
