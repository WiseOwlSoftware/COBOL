      *>--- conformance-case
      *> id: exit-program-in-a-global-declarative-85
      *> rules: [1985-SR-X.5.4.3-2, 1985-GR-X.5.4.4-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the EXIT PROGRAM statement
      *>    stands in the text of the GLOBAL declarative"}
      *> control: exit-program-in-a-global-declarative-85-control
      *>---
      *> §1985:X.5.4.3 SR2: "The EXIT PROGRAM statement must not appear
      *> in a declarative procedure in which the GLOBAL phrase is
      *> specified."
      *> §1985:X.5.4.4 GR4: "An EXIT PROGRAM statement must not be
      *> executed while executing within the range of a declarative
      *> procedure in which the GLOBAL phrase is specified"
      *> The paragraph EX-P of the GLOBAL declarative of the called
      *> program holds EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EPGDM.
       PROCEDURE DIVISION.
       M-P.
           CALL "EPGDS".
           DISPLAY "BACK".
           STOP RUN.
       END PROGRAM EPGDM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EPGDS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "EPGDS.DAT" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "DECLARATIVE " FS.
       EX-P.
<<         EXIT PROGRAM.
       END DECLARATIVES.
       M SECTION.
       S-P.
           OPEN OUTPUT F1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM EPGDS.
