      *>--- conformance-case
      *> id: GR-8_5_3_1-p7-legal
      *> rules: [GR-8.5.3.1-p7, 2014-GR-8.5.3-p7, 2002-GR-8.5.3-p7]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1 p7 (§2014:8.5.3, §2002:8.5.3): locale
      *> specifications of two PICTURE clauses match if "both specify the
      *> same SIZE phrase in the LOCALE phrase of the PICTURE clause, and
      *> both specify the LOCALE phrase without a locale-name". Neither
      *> LOCALE phrase has a locale-name and the sizes are equal, so the
      *> two declarations of T1 are equivalent and the CALL is legal.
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
