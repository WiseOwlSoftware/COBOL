      *>--- conformance-case
      *> id: use-file-phrase-exception-not-i-o
      *> rules: [SR-14.9.49.3-13, 2014-SR-14.9.45.2-13,
      *>     2002-SR-14.8.45.2-13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: use-file-and-exception-once-refusal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.3 SR13: "Exception-name-2 shall be an
      *> exception-name beginning with 'EC-I-O'." The marked line
      *> breaks it: EC-SIZE, a later exception-name of the statement, does
      *> not begin with EC-I-O. Fails if only the first is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4USENIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C4USENIOF1.dat".
           SELECT F2 ASSIGN TO "C4USENIOF2.dat".
           SELECT F3 ASSIGN TO "C4USENIOF3.dat".
           SELECT F4 ASSIGN TO "C4USENIOF4.dat".
           SELECT F5 ASSIGN TO "C4USENIOF5.dat".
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
       E2 SECTION. USE AFTER STANDARD ERROR PROCEDURE ON F2.
       E2P.
           CONTINUE.
       E3 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-AT-END FILE F3.
       E3P.
           CONTINUE.
       E4 SECTION. USE AFTER EXCEPTION CONDITION EC-I-O-AT-END FILE F4.
       E4P.
           CONTINUE.
<<     E5 SECTION. USE AFTER EC EC-I-O-EOP FILE F5 EC-SIZE FILE F5.
       E5P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "OK".
           STOP RUN.
