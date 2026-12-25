      *>--- conformance-case
      *> id: e85-seq-write-of-subordinate-item
      *> rules: [1985-SR-VII.4.7.3-2]
      *> flag: {kind: syntax, at: [85], why: "the description of the
      *>    record is in the program"}
      *> control: e85-seq-write-of-subordinate-item-control
      *> source-format: fixed
      *>---
      *> §1985:VII.4.7.3 SR2: "Record-name-1 is the name of a logical
      *> record in the File Section of the Data Division and may be
      *> qualified."
      *> F-V is a data item in the record F-R and no record. The line
      *> marked << is the violation; the control
      *> e85-seq-write-of-subordinate-item-control writes the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DWSF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "S7DWSF.DAT"
               ORGANIZATION IS SEQUENTIAL.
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
<<         WRITE F-V.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "EARLY END".
           DISPLAY F-R.
           CLOSE F.
           STOP RUN.
