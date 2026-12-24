      *>--- conformance-case
      *> id: suite14-external-record-delimiter-differs
      *> rules: [GR-12.4.5.3-1, 2014-GR-12.4.4.3-1, 2002-GR-12.3.4.3-1]
      *> requires: [A.3-26]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.3 GR1: "Either the STANDARD-1 phrase or a
      *> consistent value of feature-name-1 in the RECORD DELIMITER
      *> clause."
      *> The first entry has the STANDARD-1 phrase and the second a
      *> feature-name. LINE-SEQUENTIAL is a feature-name of this
      *> implementor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WQW0S7M.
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
           CALL "WQW0S7M2"
           STOP RUN.
       END PROGRAM WQW0S7M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WQW0S7M2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "SUITEXTF"
               RECORD DELIMITER IS LINE-SEQUENTIAL.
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
       END PROGRAM WQW0S7M2.
