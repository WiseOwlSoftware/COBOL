      *>--- conformance-case
      *> id: e85-idx-rewrite-record-not-of-file
      *> rules: [1985-SR-IX.4.6.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: e85-idx-rewrite-record-not-of-file-control
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.6.3 SR2: "Record-name-1 is the name of a logical
      *> record in the File Section of the Data Division and may be
      *> qualified." W-R is a record of the Working-Storage Section, of
      *> the same size as F-R, the record of F. The REWRITE statement
      *> names W-R. The line marked << is the violation; the control
      *> e85-idx-rewrite-record-not-of-file-control has a legal one
      *> there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85G6F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85G6F.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS X-K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R.
           05 X-K PIC X(2).
           05 X-V PIC X(2).
       WORKING-STORAGE SECTION.
       01  W-R PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "K1V1" TO F-R.
           WRITE F-R INVALID KEY DISPLAY "INVALID".
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "EARLY END".
           MOVE "K1V2" TO F-R W-R.
<<         REWRITE W-R INVALID KEY DISPLAY "INVALID".
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "EARLY END".
           DISPLAY F-R.
           CLOSE F.
           STOP RUN.
