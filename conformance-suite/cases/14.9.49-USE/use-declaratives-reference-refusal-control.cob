      *>--- conformance-case
      *> id: use-declaratives-reference-refusal-control
      *> rules: [SR-14.9.49.3-1, 2014-SR-14.9.45.2-1,
      *>     2002-SR-14.8.45.2-1, SR-14.9.49.3-3, 2014-SR-14.9.45.2-3,
      *>     2002-SR-14.8.45.2-3, SR-14.9.49.3-4, 2014-SR-14.9.45.2-4,
      *>     2002-SR-14.8.45.2-4, FMT-14.2.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The legal twin of the refused forms of ISO 14.9.49.3 SR1, SR3
      *> and SR4: each USE stands alone right after its section header,
      *> no declarative refers outside, and the declarative paragraph
      *> DP1 is referenced from another declarative section and from
      *> the main section by PERFORM only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4USEOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C4USEOKF1.dat".
           SELECT F2 ASSIGN TO "C4USEOKF2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(4).
       FD F2.
       01 F2-R PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION. USE AFTER STANDARD ERROR PROCEDURE ON F1.
           DISPLAY "D1".
       DP1.
           CONTINUE.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       DP2.
           PERFORM DP1.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM DP1.
           CONTINUE.
           DISPLAY "OK".
           STOP RUN.
       M-END.
           CONTINUE.
