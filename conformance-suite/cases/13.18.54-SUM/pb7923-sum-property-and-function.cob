      *>--- conformance-case
      *> id: pb7923-sum-property-and-function
      *> rules: [SR-13.18.54.3-5]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it reads the report file back, and the report
      *> writer logical record structure of that file is defined by
      *> the implementor.
      *> ISO §2023:13.18.54.3 SR5 (§2002:13.16.52.2 SR5) makes an
      *> addend that is not a report item a numeric data item outside
      *> the report section. An object property and a
      *> function-identifier are identifiers (§2023:8.4.3.1.3 SR1)
      *> that reference such items. PN is 3 and the function's value
      *> 4, and each of the two GENERATE statements adds them, so the
      *> final control footing prints 06 and 08: the digits 0, 6, 0,
      *> 8.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7923KA.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PN PIC 9 VALUE 3 PROPERTY.
       PROCEDURE DIVISION.
       END FACTORY.
       END CLASS PB7923KA.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7923FA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 4 TO R
           GOBACK.
       END FUNCTION PB7923FA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7923PA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7923KA
           PROPERTY PN
           FUNCTION PB7923FA.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb7923A.txt".
           SELECT CHK ASSIGN TO "pb7923A.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-B.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE FACTORY OF PB7923KA.
       01  E PIC X VALUE "N".
       REPORT SECTION.
       RD  R-B CONTROL IS FINAL.
       01  D TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  F TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SUM PN OF O.
           02  COLUMN 4 PIC 99 SUM PB7923FA().
       PROCEDURE DIVISION.
       MAIN-P.
           SET O TO PB7923KA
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
       END PROGRAM PB7923PA.
