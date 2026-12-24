      *>--- conformance-case
      *> id: suite14_external_record_delimiter_same
      *> rules: [GR-12.4.5.3-1, 2014-GR-12.4.4.3-1, 2002-GR-12.3.4.3-1,
      *>    SR-12.4.5.11.3-1, 2014-SR-12.4.4.10.2-1,
      *>    2002-SR-12.3.4.11.2-1]
      *> accept: {from: 2002}
      *> requires: [A.3-26]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.3 GR1: "all file control entries in the run unit
      *> that reference this file connector shall have"
      *> Two programs describe one external file connector for
      *> variable-length records, both with the STANDARD-1 phrase of the
      *> RECORD DELIMITER clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1AJLXIA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF
               ASSIGN TO "SUITEXTF"
               RECORD DELIMITER IS STANDARD-1.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL
          RECORD IS VARYING FROM 4 TO 8.
       01 ER.
          05 EK PIC X(4).
          05 ED PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT EF
           MOVE "KEY1DAT1" TO ER
           WRITE ER
           CALL "W1AJLXIA2"
           STOP RUN.
       END PROGRAM W1AJLXIA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1AJLXIA2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "SUITEXTF"
               RECORD DELIMITER IS STANDARD-1.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL
          RECORD IS VARYING FROM 4 TO 8.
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
       END PROGRAM W1AJLXIA2.
