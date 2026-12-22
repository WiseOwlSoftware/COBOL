      *>--- conformance-case
      *> id: pb7923-sum-alphanumeric-property
      *> rules: [SR-13.18.54.3-5, 2002-SR-13.16.52.2-5]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The refusal beside pb7923-sum-property-and-function. ISO
      *> §2023:13.18.54.3 SR5: the addend is a numeric data item; the
      *> property PN is alphanumeric.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7923KB.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PN PIC X VALUE "3" PROPERTY.
       PROCEDURE DIVISION.
       END FACTORY.
       END CLASS PB7923KB.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7923FB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 4 TO R
           GOBACK.
       END FUNCTION PB7923FB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7923PB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7923KB
           PROPERTY PN
           FUNCTION PB7923FB.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb7923B.txt".
           SELECT CHK ASSIGN TO "pb7923B.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-B.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE FACTORY OF PB7923KB.
       01  E PIC X VALUE "N".
       REPORT SECTION.
       RD  R-B CONTROL IS FINAL.
       01  D TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  F TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SUM PN OF O.
           02  COLUMN 4 PIC 99 SUM PB7923FB().
       PROCEDURE DIVISION.
       MAIN-P.
           SET O TO PB7923KB
           OPEN OUTPUT RPT
           INITIATE R-B
           GENERATE D
           GENERATE D
           TERMINATE R-B
           CLOSE RPT
           OPEN INPUT CHK
           PERFORM UNTIL E = "Y"
               READ CHK
                   AT END MOVE "Y" TO E
                   NOT AT END
                       IF CHK-REC IS NUMERIC DISPLAY CHK-REC END-IF
               END-READ
           END-PERFORM
           CLOSE CHK
           STOP RUN.
       END PROGRAM PB7923PB.
