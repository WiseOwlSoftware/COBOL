      *>--- conformance-case
      *> id: sum_upon_detail_qualified_by_its_report
      *> rules: [2002-SR-13.16.52.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.16.52.2 SR6: "Data-name-2 shall be the name of a
      *> detail. It may be qualified by a report-name." R-1 and R-2
      *> have each a detail DET-A. The counter of R-1 adds WS-A UPON
      *> DET-A OF R-1: the two details of R-1 add 11 and 5, the detail
      *> of R-2 adds nothing. A counter that also takes the other
      *> report's detail is 36.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMUPQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "sumupq.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R-1 R-2.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 11.
       01  SUM-E PIC ZZZ9.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "D1".
       01  TYPE CF FINAL LINE PLUS 1.
           02  S-A COLUMN 1 PIC 9999 SUM WS-A UPON DET-A OF R-1.
       RD  R-2 CONTROL IS FINAL.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "D2".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R-1 R-2
           GENERATE DET-A OF R-1
           MOVE 20 TO WS-A
           GENERATE DET-A OF R-2
           MOVE 5 TO WS-A
           GENERATE DET-A OF R-1
           MOVE S-A TO SUM-E
           DISPLAY "SUM " SUM-E
           TERMINATE R-1 R-2
           CLOSE PRT
           STOP RUN.
