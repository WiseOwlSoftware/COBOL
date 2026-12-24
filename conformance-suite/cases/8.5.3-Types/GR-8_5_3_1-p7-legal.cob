      *>--- conformance-case
      *> id: GR-8_5_3_1-p7-legal
      *> rules: [GR-8.5.3.1-p7, 2014-GR-8.5.3-p7]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.3.1 (Types). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2023 new-04 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> control: both LOCALE without a locale-name; prints CONFORMS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQSUB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T1 TYPEDEF STRONG.
           05 F PIC +$9(5).99 LOCALE SIZE 16.
           05 G PIC 9(3).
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
           05 F PIC +$9(5).99 LOCALE SIZE 16.
           05 G PIC 9(3).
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
           05 F PIC +$9(5).99 LOCALE SIZE 16.
           05 G PIC 9(3).
       01 L TYPE T1.
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM EQSUB.
