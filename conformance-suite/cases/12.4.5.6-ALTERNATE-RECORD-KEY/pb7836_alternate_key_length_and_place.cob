      *>--- conformance-case
      *> id: pb7836_alternate_key_length_and_place
      *> rules: [GR-12.4.5.6.4-3, 2014-GR-12.4.4.5.3-3,
      *>    2002-GR-12.3.4.5.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: which fixed file attributes OPEN validates is
      *> the implementor's (§2023:14.9.27.4 GR10, §2014:14.9.26.3 GR8,
      *> §2002:14.8.26.3 GR8; docs/CONFORMANCE.md DOC-A.1-129: an
      *> indexed file's key table).
      *> §2023:12.4.5.6.4 GR3 (§2014:12.4.4.5.3, §2002:12.3.4.5.3): the
      *> data description of the alternate record key and its relative
      *> location within the record "shall be the same as that used
      *> when the physical file was created". IX-M creates the file
      *> with a two-character alternate key at character 5. IX-S
      *> describes the same key: 00. IX-L describes three characters at
      *> 5, and IX-P two characters at 7: the comparison fails and each
      *> OPEN is unsuccessful with 39.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7836A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-M ASSIGN TO "pb7836a.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS M-KEY
               ALTERNATE RECORD KEY IS M-ALT
               FILE STATUS IS ST.
           SELECT IX-L ASSIGN TO "pb7836a.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS L-KEY
               ALTERNATE RECORD KEY IS L-ALT
               FILE STATUS IS ST.
           SELECT IX-P ASSIGN TO "pb7836a.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS P-KEY
               ALTERNATE RECORD KEY IS P-ALT
               FILE STATUS IS ST.
           SELECT IX-S ASSIGN TO "pb7836a.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS S-KEY
               ALTERNATE RECORD KEY IS S-ALT
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD IX-M.
       01 M-REC.
          05 M-KEY PIC X(4).
          05 M-ALT PIC X(2).
          05 M-D PIC X(4).
       FD IX-L.
       01 L-REC.
          05 L-KEY PIC X(4).
          05 L-ALT PIC X(3).
          05 L-D PIC X(3).
       FD IX-P.
       01 P-REC.
          05 P-KEY PIC X(4).
          05 P-D PIC X(2).
          05 P-ALT PIC X(2).
          05 P-E PIC X(2).
       FD IX-S.
       01 S-REC.
          05 S-KEY PIC X(4).
          05 S-ALT PIC X(2).
          05 S-D PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IX-M
           MOVE "K001BBdata" TO M-REC
           WRITE M-REC
           CLOSE IX-M
           OPEN INPUT IX-S
           DISPLAY "SAME " ST
           CLOSE IX-S
           OPEN INPUT IX-L
           DISPLAY "LENGTH " ST
           OPEN INPUT IX-P
           DISPLAY "PLACE " ST
           STOP RUN.
