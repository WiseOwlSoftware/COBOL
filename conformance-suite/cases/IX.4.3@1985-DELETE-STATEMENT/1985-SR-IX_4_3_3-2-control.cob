      *>--- conformance-case
      *> id: 1985-SR-IX_4_3_3-2-control
      *> rules: [1985-SR-IX.4.3.3-2]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.3.3 SR2: "The INVALID KEY phrase must be specified
      *> for a DELETE statement which references a file which is not in
      *> sequential access mode and for which an applicable USE AFTER
      *> STANDARD EXCEPTION procedure is not specified." The program
      *> without the violation; the control of 1985-SR-IX_4_3_3-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CVC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85CVC1.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM RECORD KEY IS F1-K.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-K PIC X(2).
           05  F1-V PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE "K1ONE" TO F1-REC.
           WRITE F1-REC INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F1.
           OPEN I-O F1.
           MOVE "K1" TO F1-K.
           DELETE F1 RECORD INVALID KEY DISPLAY "NOT DELETED".
           READ F1 INVALID KEY DISPLAY "GONE".
           CLOSE F1.
           STOP RUN.
