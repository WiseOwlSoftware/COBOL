      *>--- conformance-case
      *> id: e85-idx-write-of-subordinate-item
      *> rules: [1985-SR-IX.4.9.3-2]
      *> flag: {kind: syntax, at: [85], why: "the description of the
      *>    record is in the program"}
      *> control: e85-idx-write-of-subordinate-item-control
      *> source-format: fixed
      *>---
      *> §1985:IX.4.9.3 SR2: "Record-name-1 is the name of a logical
      *> record in the File Section of the Data Division and may be
      *> qualified."
      *> F-V is a data item in the record F-R and no record. The line
      *> marked << is the violation; the control
      *> e85-idx-write-of-subordinate-item-control writes the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DWIF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "S7DWIF.DAT"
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
<<         WRITE F-V INVALID KEY DISPLAY "INVALID".
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "EARLY END".
           DISPLAY F-R.
           CLOSE F.
           STOP RUN.
