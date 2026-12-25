      *>--- conformance-case
      *> id: l1-use-sr8-file-in-two-statements
      *> rules: [SR-14.9.49.3-8, 2014-SR-14.9.45.2-8,
      *>     2002-SR-14.8.45.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: use-file-and-exception-once-refusal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.3 SR8: "The same file-name shall not appear in
      *> more than one USE AFTER EXCEPTION statement within the same
      *> procedure division." The marked line breaks it: F1 is named by
      *> a second USE statement, there as a later file-name of the list.
      *> Fails if only the first file-name of each statement is compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1USE8N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "L1USE8NF1.dat".
           SELECT F2 ASSIGN TO "L1USE8NF2.dat".
           SELECT F3 ASSIGN TO "L1USE8NF3.dat".
           SELECT F4 ASSIGN TO "L1USE8NF4.dat".
           SELECT F5 ASSIGN TO "L1USE8NF5.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(4).
       FD F2.
       01 F2-R PIC X(4).
       FD F3.
       01 F3-R PIC X(4).
       FD F4.
       01 F4-R PIC X(4).
       FD F5.
       01 F5-R PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       E1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       E1P.
           CONTINUE.
<<     E2 SECTION. USE AFTER STANDARD ERROR PROCEDURE ON F2 F1.
       E2P.
           CONTINUE.
       E3 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-AT-END FILE F3.
       E3P.
           CONTINUE.
       E4 SECTION. USE AFTER EXCEPTION CONDITION EC-I-O-AT-END FILE F4.
       E4P.
           CONTINUE.
       E5 SECTION. USE AFTER EXCEPTION CONDITION EC-I-O-EOP FILE F5.
       E5P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "OK".
           STOP RUN.
