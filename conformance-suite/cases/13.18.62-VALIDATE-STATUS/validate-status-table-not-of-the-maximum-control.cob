      *>--- conformance-case
      *> id: validate-status-table-not-of-the-maximum-control
      *> rules: [SR-13.18.62.3-7, 2002-SR-13.16.60.2-6,
      *>    2014-SR-13.18.62.2-7]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of validate-status-table-not-of-the-maximum: the
      *> status table has as many occurrences as the maximum of IN-X, 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTDEPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 3.
       01  IN-REC.
           05  IN-X PIC 9 OCCURS 1 TO 3 TIMES DEPENDING ON CNT.
       01  ERR-TAB.
           05 ERR-T PIC X OCCURS 3 VAL-STATUS "E" WHEN ERROR FOR IN-X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "123" TO IN-REC.
           VALIDATE IN-REC.
           DISPLAY "OK".
           STOP RUN.
