      *>--- conformance-case
      *> id: 2014-GR-12_4_4_11_3-4
      *> rules: [2014-GR-12.4.4.11.3-4, 2002-GR-12.3.4.12.3-4,
      *>    GR-12.4.5.12.4-4, 2002-GR-12.3.4.5.3-5,
      *>    2014-GR-12.4.4.5.3-5, GR-12.4.5.6.4-5, 2002-SR-13.3.4.2-6,
      *>    2014-SR-13.4.4.2-6]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.12.4 GR4 (§2014:12.4.4.11.3 GR4 and
      *> §2002:12.3.4.12.3 GR4 the same): the key items described in one
      *> record description entry hold for every record description entry
      *> of the file.
      *> The record key PK is B-K of the record B-R and C-K of the record
      *> C-R; the records are written through A-R, which has no items.
      *> The key of BByy22 is BB22 and that of AAzz11 is AA11, so the
      *> second comes first.
      *> Fails if a record written through A-R has no key or another key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D341.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d34.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK SOURCE IS B-K C-K
               ALTERNATE RECORD KEY IS B-ALT
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  A-R PIC X(6).
       01  B-R.
           05 B-K PIC X(2).
           05 B-ALT PIC X(2).
           05 FILLER PIC X(2).
       01  C-R.
           05 FILLER PIC X(4).
           05 C-K PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "BByy22" TO A-R  WRITE A-R
           MOVE "AAzz11" TO A-R  WRITE A-R
           CLOSE F
           OPEN INPUT F
           READ F NEXT RECORD
           DISPLAY "P " A-R
           MOVE "BB" TO B-K
           MOVE "22" TO C-K
           READ F KEY IS PK INVALID KEY DISPLAY "NO" END-READ
           DISPLAY "K " A-R
           MOVE "zz" TO B-ALT
           READ F KEY IS B-ALT INVALID KEY DISPLAY "NO" END-READ
           DISPLAY "A " A-R
           CLOSE F
           STOP RUN.
