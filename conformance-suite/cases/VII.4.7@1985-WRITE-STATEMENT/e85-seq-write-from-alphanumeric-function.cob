      *>--- conformance-case
      *> id: e85-seq-write-from-alphanumeric-function
      *> rules: [1985-SR-VII.4.7.3-1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.7.3 SR1: "If identifier-1 is a function-identifier,
      *> it must reference an alphanumeric function."
      *> UPPER-CASE is an alphanumeric function (§1985:A.2.44), so it is
      *> accepted as identifier-1 of the FROM phrase. Its value goes to
      *> the record by the rules of the MOVE statement, and the file
      *> holds it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DWFF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "S7DWFF.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R PIC X(5).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           WRITE F-R FROM FUNCTION UPPER-CASE ("abc").
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "EARLY END".
           DISPLAY "(" F-R ")".
           CLOSE F.
           STOP RUN.
