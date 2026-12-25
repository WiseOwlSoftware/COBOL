      *>--- conformance-case
      *> id: e85-rel-go-to-declarative
      *> rules: [1985-GR-VIII.4.8.4-3]
      *> flag: {kind: syntax, at: [85], why: "the reference and the declaratives are in the program"}
      *> control: e85-rel-go-to-declarative-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.8.4 GR3: "Procedure-names associated with a USE
      *> statement may be referenced in a different declarative section
      *> or in a nondeclarative procedure only with a PERFORM
      *> statement." D1-Q is a paragraph of the USE procedure of F. A
      *> nondeclarative paragraph names it in a GO TO statement. The
      *> line marked << is the violation; the control
      *> e85-rel-go-to-declarative-control has a legal one there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85G8F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85G8F.DAT"
               ORGANIZATION IS RELATIVE.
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
<<         GO TO D1-Q.
       M2.
           DISPLAY "RETURNED".
           STOP RUN.
