      *>--- conformance-case
      *> id: 2014-SR-12_4_4_5_2-4
      *> rules: [2014-SR-12.4.4.5.2-4, 2014-FMT-12.4.4.5.1,
      *>    2002-SR-12.3.4.5.2-4, SR-12.4.5.6.3-4, 2002-FMT-12.3.4.5.1]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.6.3 SR4 (§2014:12.4.4.5.2 SR4 and §2002:12.3.4.5.2
      *> SR4 the same): an alternate key shall not begin at the first
      *> byte of the prime key, but "This restriction does not apply in
      *> the case where either key is specified using the SOURCE
      *> phrase".
      *> F: the alternate key AK has the phrase and begins with the
      *> prime key K. The record 001BBB is found by AK.
      *> G: the prime key PK has the phrase, and the alternate key GK,
      *> a data item, is its first component. Two records have GK 001;
      *> READ KEY IS GK gives the first of the duplicates "that was
      *> released to the operating environment" (§2023:14.9.30.4 GR32),
      *> 001BBB, which is not the lower prime key.
      *> Fails if the phrase at one of the two keys does not lift the
      *> restriction.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A4S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a4s.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS AK SOURCE IS K B
               FILE STATUS IS FS.
           SELECT G ASSIGN TO "a4sg.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK SOURCE IS GK GB
               ALTERNATE RECORD KEY IS GK WITH DUPLICATES
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(3).
          05 B PIC X(3).
       FD G.
       01 GR.
          05 GK PIC X(3).
          05 GB PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "001BBB" TO R
           WRITE R
           MOVE "002AAA" TO R
           WRITE R
           CLOSE F
           OPEN INPUT F
           MOVE "001" TO K
           MOVE "BBB" TO B
           READ F KEY IS AK
           DISPLAY "R=" FS " " R
           CLOSE F
           OPEN OUTPUT G
           MOVE "001BBB" TO GR
           WRITE GR
           MOVE "001AAA" TO GR
           WRITE GR
           CLOSE G
           OPEN INPUT G
           MOVE "001" TO GK
           READ G KEY IS GK
           DISPLAY "G=" FS (1:1) " " GR
           CLOSE G
           STOP RUN.
