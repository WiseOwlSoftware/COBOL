      *>--- conformance-case
      *> id: 2014-GR-12_4_4_5_3-5
      *> rules: [2014-GR-12.4.4.5.3-5, 2002-GR-12.3.4.5.3-5,
      *>    GR-12.4.5.6.4-5]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.6.4 GR5 (§2014:12.4.4.5.3 GR5 and §2002:12.3.4.5.3
      *> GR5 the same): where a file has more than one record description
      *> entry, the key items described in one of them hold for every
      *> record: the character positions they name are "implicitly
      *> referenced as keys for all other record description entries of
      *> that file".
      *> The alternate key AK is C then B of the record RA; the records
      *> are written through RB, which has no items. The key of 01ZZ22 is
      *> 22ZZ and that of 02AA11 is 11AA, so the second comes first.
      *> Fails if a record written through RB has no key or another key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A5G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a5g.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS AK SOURCE IS C B
               COLLATING SEQUENCE IS STD1
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 RA.
          05 K PIC X(2).
          05 B PIC X(2).
          05 C PIC X(2).
       01 RB PIC X(6).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "01ZZ22" TO RB
           WRITE RB
           MOVE "02AA11" TO RB
           WRITE RB
           CLOSE F
           OPEN INPUT F
           MOVE "22" TO C
           MOVE "ZZ" TO B
           READ F KEY IS AK
           DISPLAY "R=" FS " " RB
           MOVE "00" TO C B
           START F KEY IS > AK
           READ F NEXT
           DISPLAY "N1=" RB
           READ F NEXT
           DISPLAY "N2=" RB
           CLOSE F
           STOP RUN.
