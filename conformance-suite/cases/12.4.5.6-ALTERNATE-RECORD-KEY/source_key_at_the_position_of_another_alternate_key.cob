      *>--- conformance-case
      *> id: source_key_at_the_position_of_another_alternate_key
      *> rules: [SR-12.4.5.6.3-4, 2014-SR-12.4.4.5.2-4,
      *>    2002-SR-12.3.4.5.2-4]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.6.3 SR4 (§2014:12.4.4.5.2 SR4 and §2002:12.3.4.5.2
      *> SR4 the same): an alternate key shall not begin at the first
      *> byte "of the prime record key, or of another alternate record
      *> key. This restriction does not apply in the case where either
      *> key is specified using the SOURCE phrase."
      *> The alternate key AK has the phrase and begins with the
      *> alternate key A1; the prime key K stands elsewhere. A1 has
      *> duplicates, so a READ by A1 gives the first record written
      *> with BBB, and a READ by AK, A1 and B together, the second.
      *> Fails if the phrase lifts the restriction only between an
      *> alternate key and the prime key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCALT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "srcalt.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS A1 WITH DUPLICATES
               ALTERNATE RECORD KEY IS AK SOURCE IS A1 B
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(3).
          05 A1 PIC X(3).
          05 B PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "001AAA222" TO R
           WRITE R
           MOVE "002BBB222" TO R
           WRITE R
           MOVE "003BBB111" TO R
           WRITE R
           CLOSE F
           OPEN INPUT F
           MOVE SPACES TO R
           MOVE "BBB" TO A1
           READ F KEY IS A1
           DISPLAY "A1=" FS (1:1) " " R
           MOVE SPACES TO R
           MOVE "BBB" TO A1
           MOVE "111" TO B
           READ F KEY IS AK
           DISPLAY "AK=" FS (1:1) " " R
           CLOSE F
           STOP RUN.
