      *>--- conformance-case
      *> id: suite14-record-delimiter-no-record-clause
      *> rules: [SR-12.4.5.11.3-1, 2014-SR-12.4.4.10.2-1,
      *>    2002-SR-12.3.4.11.2-1]
      *> requires: [A.3-26]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.10.2 SR1: "The RECORD DELIMITER clause may be
      *> specified only for variable-length records."
      *> No RECORD clause is written, and this implementor gives a file
      *> with one record description fixed-length records then.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WNBT8XB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "SUITRECD"
               RECORD DELIMITER IS STANDARD-1.
       DATA DIVISION.
       FILE SECTION.
       FD SF.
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
