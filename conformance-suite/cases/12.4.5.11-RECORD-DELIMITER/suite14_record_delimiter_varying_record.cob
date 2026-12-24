      *>--- conformance-case
      *> id: suite14_record_delimiter_varying_record
      *> rules: [SR-12.4.5.11.3-1, 2014-SR-12.4.4.10.2-1,
      *>    2002-SR-12.3.4.11.2-1]
      *> accept: {from: 2002}
      *> requires: [A.3-26]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.10.2 SR1: "The RECORD DELIMITER clause may be
      *> specified only for variable-length records."
      *> RECORD IS VARYING specifies variable-length records, so the
      *> RECORD DELIMITER clause may be written. The counterpart of the
      *> case with fixed-length records.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WY8S61O.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "SUITRECD"
               RECORD DELIMITER IS STANDARD-1.
       DATA DIVISION.
       FILE SECTION.
       FD SF RECORD IS VARYING FROM 1 TO 8.
       01 SR PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT SF
           MOVE "ABCDEFGH" TO SR
           WRITE SR
           CLOSE SF
           OPEN INPUT SF
           MOVE SPACES TO SR
           READ SF
           DISPLAY SR
           CLOSE SF
           STOP RUN.
