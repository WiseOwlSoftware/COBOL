      *>--- conformance-case
      *> id: e85-idx-write-of-subordinate-item-control
      *> rules: [1985-SR-IX.4.9.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.9.3 SR2: "Record-name-1 is the name of a logical
      *> record in the File Section of the Data Division and may be
      *> qualified."
      *> The control of e85-idx-write-of-subordinate-item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DWIC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "S7DWIC.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F-K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R.
           05 F-K PIC X(2).
           05 F-V PIC X(2).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "K1V1" TO F-R.
           WRITE F-R INVALID KEY DISPLAY "INVALID".
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "EARLY END".
           DISPLAY F-R.
           CLOSE F.
           STOP RUN.
