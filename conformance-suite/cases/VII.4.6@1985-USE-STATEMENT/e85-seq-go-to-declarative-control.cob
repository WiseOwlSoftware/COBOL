      *>--- conformance-case
      *> id: e85-seq-go-to-declarative-control
      *> rules: [1985-GR-VII.4.6.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.6.4 GR3: "Procedure-names associated with a USE
      *> statement may be referenced in a different declarative section
      *> or in a nondeclarative procedure only with a PERFORM
      *> statement." D1-Q is a paragraph of the USE procedure of F. A
      *> nondeclarative paragraph names it in a PERFORM statement,
      *> which returns. The control of e85-seq-go-to-declarative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85G7C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85G7C.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "USE PROCEDURE".
       D1-Q.
           DISPLAY "DECLARATIVE PARAGRAPH".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F.
           CLOSE F.
           PERFORM D1-Q.
       M2.
           DISPLAY "RETURNED".
           STOP RUN.
