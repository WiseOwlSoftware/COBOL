      *>--- conformance-case
      *> id: rw85-report-file-clauses-ok
      *> rules: [1985-GR-XIII.2.3.4-4, 1985-SR-XIII.2.4.3-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of rw85-report-file-relative and rw85-report-file-
      *> same-record-area: a report file with sequential organization
      *> in a SAME AREA clause without the RECORD phrase. The first
      *> detail is on line 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RF00.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RF00.TXT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OTH ASSIGN TO "SE85RF00.DAT".
       I-O-CONTROL.
           SAME AREA FOR PRT OTH.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  OTH.
       01  OTH-REC PIC X(9).
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES FIRST DETAIL 5.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LINE-COUNTER " WS-LC-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
