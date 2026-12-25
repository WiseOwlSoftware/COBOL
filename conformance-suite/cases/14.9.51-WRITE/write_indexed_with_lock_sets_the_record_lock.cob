      *>--- conformance-case
      *> id: write_indexed_with_lock_sets_the_record_lock
      *> rules: [GR-14.9.51.4-11, 2014-GR-14.9.47.3-9,
      *>    2002-GR-14.8.47.3-8]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.4 GR11 (§2014:14.9.47.3 GR9 and §2002:14.8.47.3
      *> GR8 likewise): with the WITH LOCK phrase "the record lock
      *> associated with the record written is set when the execution
      *> of the WRITE statement is successful."
      *> The file is indexed. F1 writes record A WITH LOCK and record B
      *> without the phrase. F2 is refused record A, status 51, and
      *> reads record B. After F1 has released its locks F2 reads
      *> record A. Fails when the WRITE of an indexed file ignores the
      *> phrase (00 for the first read) or locks each record it writes
      *> (51 for the second).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LKWRITX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "lkwritx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS K1
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               SHARING WITH ALL OTHER
               FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "lkwritx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS K2
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
           05 K1 PIC X.
           05 V1 PIC X(4).
       FD  F2.
       01  R2.
           05 K2 PIC X.
           05 V2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  S1 PIC XX.
       01  S2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN I-O F1
           OPEN I-O F2
           MOVE "ALOCK" TO R1
           WRITE R1 WITH LOCK
           DISPLAY "WRITE WITH LOCK " S1
           MOVE "BFREE" TO R1
           WRITE R1
           DISPLAY "WRITE           " S1
           MOVE "A" TO K2
           READ F2
           DISPLAY "READ A " S2
           MOVE "B" TO R2
           READ F2
           DISPLAY "READ B " S2 " " R2
           UNLOCK F1 RECORDS
           MOVE "A" TO R2
           READ F2
           DISPLAY "READ A " S2 " " R2
           CLOSE F1 F2
           STOP RUN.
