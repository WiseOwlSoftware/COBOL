      *>--- conformance-case
      *> id: pb7992-report-varying-named-like-a-constant
      *> rules: [SR-13.18.64.3-2, 2014-SR-13.18.64.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.64.3 SR2 (§2002:13.16.62.2 SR2, §2014:13.18.64.2
      *> SR2): "Data-name-1 shall not be defined elsewhere in the source
      *> element". §2023:8.3.2.2 lets a constant-name and a data-name be one
      *> word, but the constant entry defines the word, so this rule
      *> refuses data-name-1: COBOL1559. The legal control is
      *> pb7992_varying_name_elsewhere_and_exception_3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7992C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P7992C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPX.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  KON CONSTANT AS 5.
       REPORT SECTION.
       RD  RPX PAGE LIMIT 20 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 3
                   VARYING KON SOURCE W.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE RPX
           GENERATE DET
           TERMINATE RPX
           CLOSE PRT
           STOP RUN.
