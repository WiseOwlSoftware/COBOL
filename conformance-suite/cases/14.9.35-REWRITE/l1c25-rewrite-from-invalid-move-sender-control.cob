      *>--- conformance-case
      *> id: l1c25-rewrite-from-invalid-move-sender-control
      *> rules: [SR-14.9.35.3-6, 2014-SR-14.9.33.2-5,
      *>    2002-SR-14.8.33.2-6]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> The control of
      *> l1c25-rewrite-from-invalid-move-sender:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C25N6-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R-FILE ASSIGN TO "L1C25N6.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD R-FILE.
       01 R-REC PIC 9(5).
       WORKING-STORAGE SECTION.
       01 WS-ALPHA PIC 9(5) VALUE 12345.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT R-FILE.
           MOVE 1 TO R-REC.
           WRITE R-REC.
           CLOSE R-FILE.
           OPEN I-O R-FILE.
           READ R-FILE.
           REWRITE R-REC FROM WS-ALPHA.
           CLOSE R-FILE.
           DISPLAY "OK"
           STOP RUN.
