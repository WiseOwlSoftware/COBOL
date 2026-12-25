      *>--- conformance-case
      *> id: pb5924-debug-line-not-source-syntax-85
      *> rules: [1985-SR-VI.7.3-p2]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-debug-line-not-source-syntax-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.7.3: "The content of a debugging line must be such
      *> that a syntactically correct program is formed with or without
      *> the debugging lines being considered as comment lines."
      *> The debugging line holds no correct statement. Considered as a
      *> comment line it would leave a correct program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGBAD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "START".
<<    D    ADD TO GIVING.
           DISPLAY "END".
           STOP RUN.
