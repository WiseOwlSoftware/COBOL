      *>--- conformance-case
      *> id: e85-rel-rewrite-record-not-of-file-control
      *> rules: [1985-SR-VIII.4.6.3-2]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.6.3 SR2: "Record-name-1 is the name of a logical
      *> record in the File Section of the Data Division and may be
      *> qualified." W-R is a record of the Working-Storage Section, of
      *> the same size as F-R, the record of F. The REWRITE statement
      *> names F-R, and the record is read back. The control of
      *> e85-rel-rewrite-record-not-of-file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85G4C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85G4C.DAT"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R PIC X(4).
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
           REWRITE F-R.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "EARLY END".
           DISPLAY F-R.
           CLOSE F.
           STOP RUN.
