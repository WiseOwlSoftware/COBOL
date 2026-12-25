      *>--- conformance-case
      *> id: 2014-FMT-12_4_4_6_1-5
      *> rules: [2014-FMT-12.4.4.6.1, 2002-FMT-12.3.4.6.1,
      *>    FMT-12.4.5.7.2]
      *> accept: {from: 2002}
      *> requires: [A.3-41]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.6.1 (§2002:12.3.4.6.1, §2023:12.4.5.7.2):
      *> COLLATING, FOR and IS are
      *> optional words: SEQUENCE ALPHANUMERIC AL. The alphabet AL orders
      *> Z before A, so the first record in the order of the key is Z,
      *> though the native sequence of the letters is A before Z.
      *> Fails if the word is required, or if the clause has no effect
      *> (A).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSNOFOR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "Z" "A"
           ALPHABET NL FOR NATIONAL IS UCS-4.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "cs_nofor.dat" ORGANIZATION INDEXED
           ACCESS SEQUENTIAL
           RECORD KEY K
           SEQUENCE ALPHANUMERIC AL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R. 05 K PIC X.
       PROCEDURE DIVISION.
           OPEN OUTPUT F.
           MOVE "Z" TO K. WRITE R.
           MOVE "A" TO K. WRITE R.
           CLOSE F.
           OPEN INPUT F.
           READ F NEXT. DISPLAY K.
           CLOSE F.
           STOP RUN.
