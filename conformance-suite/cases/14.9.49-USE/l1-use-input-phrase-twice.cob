      *>--- conformance-case
      *> id: l1-use-input-phrase-twice
      *> rules: [SR-14.9.49.3-7, 2014-SR-14.9.45.2-7,
      *>     2002-SR-14.8.45.2-7, 1985-SR-VII.4.6.3-6,
      *>     1985-SR-VIII.4.8.3-6, 1985-SR-IX.4.8.3-6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: use-open-mode-once-refusal-control
      *> requires: [A.3-36]
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.3 SR7: "The INPUT, OUTPUT, I-O, and EXTEND phrases
      *> may each be specified only once in the declaratives portion of
      *> a given procedure division." The marked line breaks it: INPUT
      *> is specified a second time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1USE7N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F2 ASSIGN TO "L1USE7NF2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F2.
       01 F2-R PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       E1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       E1P.
           CONTINUE.
       E2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       E2P.
           CONTINUE.
       E3 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON I-O.
       E3P.
           CONTINUE.
       E4 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON EXTEND.
       E4P.
           CONTINUE.
<<     E5 SECTION. USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       E5P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "OK".
           STOP RUN.
