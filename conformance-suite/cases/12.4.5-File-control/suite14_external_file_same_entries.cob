      *>--- conformance-case
      *> id: suite14_external_file_same_entries
      *> rules: [GR-12.4.5.3-1, 2014-GR-12.4.4.3-1, 2002-GR-12.3.4.3-1,
      *>    GR-8.3.2.2-p10, 2014-GR-8.3.1.1.1-p10,
      *>    2002-GR-8.3.1.1.1-p10]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.3 GR1: "all file control entries in the run unit
      *> that reference this file connector shall have"
      *> Two programs describe one external file connector with the same
      *> OPTIONAL phrase, COLLATING SEQUENCE clause, SHARING clause and
      *> LOCK MODE clause. The second closes the file the first opened
      *> and reads its record. The control of the cases in which one of
      *> these differs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1FG6304.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL EF
               ASSIGN TO "SUITEXTF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS EK
               COLLATING SEQUENCE IS AL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 ER.
          05 EK PIC X(4).
          05 ED PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT EF
           MOVE "KEY1DAT1" TO ER
           WRITE ER
           CALL "W1FG63042"
           STOP RUN.
       END PROGRAM W1FG6304.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1FG63042.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL EF ASSIGN TO "SUITEXTF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS EK
               COLLATING SEQUENCE IS AL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 ER.
          05 EK PIC X(4).
          05 ED PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           CLOSE EF
           OPEN INPUT EF
           READ EF NEXT
           DISPLAY ED
           CLOSE EF
           EXIT PROGRAM.
       END PROGRAM W1FG63042.
