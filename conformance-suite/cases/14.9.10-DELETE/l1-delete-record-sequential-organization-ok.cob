      *>--- conformance-case
      *> id: l1-delete-record-sequential-organization-ok
      *> rules: [2002-SR-14.8.9.2-1, 2014-SR-14.9.9.2-1,
      *>    SR-14.9.10.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> The control of l1-delete-record-sequential-organization:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DELN1-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "L1DELN1-C.dat"
               ORGANIZATION IS RELATIVE
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "AAAA" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           READ F
           DELETE F RECORD
           CLOSE F
           IF WS-ST = "00" DISPLAY "DELETED" END-IF
           STOP RUN.
