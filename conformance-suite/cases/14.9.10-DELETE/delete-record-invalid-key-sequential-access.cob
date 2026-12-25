      *>--- conformance-case
      *> id: delete-record-invalid-key-sequential-access
      *> rules: [2002-SR-14.8.9.2-2, 2014-SR-14.9.9.2-2,
      *>    SR-14.9.10.3-2, 1985-SR-VIII.4.3.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: delete-record-invalid-key-sequential-access-ok
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> ISO 14.9.10.3 SR2: "The INVALID KEY and the NOT INVALID KEY
      *> phrases shall not be specified for a DELETE RECORD statement that
      *> references a file that is in sequential access mode."
      *> Tolerated (warning, bind unchanged) under --permissive: the L1-L3
      *> CCVS phrase-placement leniency family (kb/Work PB144).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB144N1.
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
<<         DELETE R RECORD INVALID KEY CONTINUE END-DELETE
           DISPLAY "DONE"
           STOP RUN.
