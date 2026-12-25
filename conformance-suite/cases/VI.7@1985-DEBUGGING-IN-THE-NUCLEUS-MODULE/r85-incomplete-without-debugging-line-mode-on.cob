      *>--- conformance-case
      *> id: r85-incomplete-without-debugging-line-mode-on
      *> rules: [1985-SR-VI.7.3-p2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-incomplete-without-debugging-line-mode-on-control
      *> source-format: fixed
      *>---
      *> §1985:VI.7.3: "The content of a debugging line must be such
      *> that a syntactically correct program is formed with or without
      *> the debugging lines being considered as comment lines."
      *> DEBUGGING MODE is on, so the debugging line is compiled and
      *> the IF statement is complete; considered as a comment line it
      *> leaves the IF statement without a statement. Fails if only the
      *> reading of the mode in force is looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85DBMF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           IF X = "A"
<<    D    DISPLAY "DEBUGGING LINE"
           END-IF.
           DISPLAY "END".
           STOP RUN.
