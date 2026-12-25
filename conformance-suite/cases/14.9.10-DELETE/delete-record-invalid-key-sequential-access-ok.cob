      *>--- conformance-case
      *> id: delete-record-invalid-key-sequential-access-ok
      *> rules: [2002-SR-14.8.9.2-2, 2014-SR-14.9.9.2-2,
      *>    SR-14.9.10.3-2, 1985-SR-VIII.4.3.3-1]
      *> accept: {from: 85}
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> The control of delete-record-invalid-key-sequential-access:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB144N1-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "n1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS R-K.
       DATA DIVISION.
       FILE SECTION.
       FD R.
       01 R-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 R-K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT R
           MOVE "AAAA" TO R-REC
           WRITE R-REC INVALID KEY CONTINUE END-WRITE
           CLOSE R
           OPEN I-O R
           READ R AT END CONTINUE END-READ
           DELETE R RECORD END-DELETE
           DISPLAY "DONE"
           STOP RUN.
