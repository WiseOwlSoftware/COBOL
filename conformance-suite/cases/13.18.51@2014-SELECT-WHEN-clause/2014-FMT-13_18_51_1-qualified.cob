      *>--- conformance-case
      *> id: 2014-FMT-13_18_51_1-qualified
      *> rules: [2014-FMT-13.18.51.1]
      *> accept: [2014]
      *> requires: [2014-A.4.7, 2014-A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.51.1: condition-name-1 written with qualification
      *> (§2014:5.2.3). Each record has a condition-name IS-IT, so each
      *> clause needs the qualifier. The first record is text and a
      *> binary item, which the FORMAT clause makes external text and
      *> reads back by the description of the selected record; the
      *> second is text alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD VARYING FROM 1 TO 9
           FORMAT CHARACTER DATA.
       01 R1 SELECT WHEN IS-IT OF R1.
          05 T PIC X.
             88 IS-IT VALUE "A".
          05 V PIC 9(4) COMP.
       01 R2 SELECT WHEN IS-IT OF T OF R2.
          05 T PIC X.
             88 IS-IT VALUE "B".
          05 W PIC X(3).
       WORKING-STORAGE SECTION.
       01 E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "A" TO T OF R1. MOVE 1234 TO V.
           WRITE FILE F FROM R1.
           MOVE "B" TO T OF R2. MOVE "XYZ" TO W.
           WRITE FILE F FROM R2.
           CLOSE F.
           OPEN INPUT F.
           READ F. MOVE V TO E. DISPLAY T OF R1 E.
           READ F. DISPLAY T OF R2 W.
           CLOSE F.
           STOP RUN.
