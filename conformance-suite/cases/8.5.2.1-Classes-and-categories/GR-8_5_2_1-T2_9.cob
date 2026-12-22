      *>--- conformance-case
      *> id: GR-8_5_2_1-T2_9
      *> rules: [GR-8.5.2.1-T2.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.2.1. A function-pointer is refused by its class. A
      *> refusal: WiseOwl refuses the program at 2023 with COBOL1694; a
      *> compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FN1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 1 TO R.
       END FUNCTION FN1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO FN1.
       PROCEDURE DIVISION.
           DISPLAY FP.
           STOP RUN.
       END PROGRAM FPD.
