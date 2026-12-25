      *>--- conformance-case
      *> id: 1985-GR-XIII_4_5_4-18
      *> rules: [1985-GR-XIII.4.5.4-4]
      *> accept: [85, 2002, 2014]
      *> requires: [A.3-34, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.5.4 GR4: "A report file may be opened with the
      *> OUTPUT and EXTEND phrases in the same run unit." The file is
      *> opened with OUTPUT, closed without REEL, UNIT or LOCK, and
      *> opened with EXTEND; each OPEN is successful, status 00, and
      *> the report is generated a second time after the second OPEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSZ01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWOUT"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 40 CHARACTERS
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           DISPLAY "CREATED " FS.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN EXTEND RPT-FILE.
           DISPLAY "REOPENED " FS.
           INITIATE RPT.
           GENERATE DTL.
           IF LINE-COUNTER = 1
               DISPLAY "GENERATED".
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "CLOSED " FS.
           STOP RUN.
