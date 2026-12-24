      *>--- conformance-case
      *> id: 2002-GR-9_1_7_3-p4
      *> rules: [2002-GR-9.1.7.3-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: The test expects OPEN INPUT IDX-B, whose RECORD
      *> KEY sits at offset 4 where the file was created with its key at
      *> offset 0, to fail with '39'. The key position is a fixed file
      *> attribute (§2002:9.1.7.3 p4), but which fixed file attributes
      *> OPEN validates is implementor-defined (§2002:14.8.26.3 GR8), so
      *> GnuCOBOL's '00' is a permitted outcome and the expected 39
      *> is not portable. The portable test is
      *> a_later_open_leaves_the_keys_of_the_file.
      *> §2002:9.1.7.3 p4 (Organization). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KEYTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-A ASSIGN TO "KEYTST.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS A-KEY
               FILE STATUS IS WS-STAT.
           SELECT IDX-B ASSIGN TO "KEYTST.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS B-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-A.
       01  A-REC.
           05 A-KEY  PIC X(4).
           05 A-REST PIC X(12).
       FD  IDX-B.
       01  B-REC.
           05 B-LEAD PIC X(4).
           05 B-KEY  PIC X(4).
           05 B-REST PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-B SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IDX-B.
       ERR-B-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT IDX-A
           MOVE "0001AAAARECORD01" TO A-REC
           WRITE A-REC
           CLOSE IDX-A
           OPEN INPUT IDX-B
           DISPLAY WS-STAT
           STOP RUN.
