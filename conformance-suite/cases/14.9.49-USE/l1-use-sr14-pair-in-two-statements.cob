      *>--- conformance-case
      *> id: l1-use-sr14-pair-in-two-statements
      *> rules: [SR-14.9.49.3-14, 2014-SR-14.9.45.2-14,
      *>     2002-SR-14.8.45.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: use-file-and-exception-once-refusal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.3 SR14: "The same pair of exception-name-2 and
      *> file-name-2 shall not be specified in more than one USE
      *> statement within the same procedure division." The marked line
      *> breaks it: the pair EC-I-O-AT-END, F3 is specified a second
      *> time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1S14N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "L1S14NF1.dat".
           SELECT F2 ASSIGN TO "L1S14NF2.dat".
           SELECT F3 ASSIGN TO "L1S14NF3.dat".
           SELECT F4 ASSIGN TO "L1S14NF4.dat".
           SELECT F5 ASSIGN TO "L1S14NF5.dat".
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
<<     E4 SECTION. USE AFTER EXCEPTION CONDITION EC-I-O-AT-END FILE F3.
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
