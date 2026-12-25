      *>--- conformance-case
      *> id: rw85-report-file-record-delimiter
      *> rules: [1985-FMT-XIII.2.3.2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.2.3.2: the file control entry of a report file may
      *> have a RECORD DELIMITER clause with an implementor-name. The
      *> clause is for variable length records (§1985:VII.2.8.3 SR1),
      *> which RECORD CONTAINS 1 TO 80 gives the file. The report is
      *> written: OPEN and CLOSE are successful, "00", and the one
      *> detail group is on line 5, the FIRST DETAIL line, where it
      *> leaves LINE-COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RW85RDL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "rw85rdl.txt"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS SUITE-RECORD-DELIMITER
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT RECORD CONTAINS 1 TO 80 CHARACTERS
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE "--".
       01  LN-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 5.
       01  DE-1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           DISPLAY "OPEN " WS-STAT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO LN-E.
           DISPLAY "LINE " LN-E.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "CLOSE " WS-STAT.
           STOP RUN.
