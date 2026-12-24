      *>--- conformance-case
      *> id: code_identifier_alphanumeric
      *> rules: [SR-13.18.12.3-2, 2002-SR-13.16.12.2-2,
      *>    2014-SR-13.18.12.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.12.2 SR2: identifier-1 is an alphanumeric data
      *> item of fixed length. W-CODE is one, an elementary item in a
      *> group beside a table of a fixed number of occurrences. The
      *> code goes into the records of the report file, whose structure
      *> is the implementor's, so the program shows that the report is
      *> accepted and printed, and that W-CODE, changed between two
      *> details, is only read: LINE-COUNTER goes to 1 and 2, and the
      *> item keeps its value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODEIDEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "codeiden.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W-GROUP.
           05  W-TAB  PIC X OCCURS 2 TIMES.
           05  W-CODE PIC X(2) VALUE "AB".
       01  W-LINE PIC Z9.
       REPORT SECTION.
       RD  R-1 CODE IS W-CODE PAGE LIMIT IS 60 LINES.
       01  DE-1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R-1
           GENERATE DE-1
           MOVE LINE-COUNTER TO W-LINE
           DISPLAY W-CODE " LINE " W-LINE
           MOVE "XY" TO W-CODE
           GENERATE DE-1
           MOVE LINE-COUNTER TO W-LINE
           DISPLAY W-CODE " LINE " W-LINE
           TERMINATE R-1
           CLOSE PRT
           DISPLAY W-CODE
           STOP RUN.
