      *>--- conformance-case
      *> id: r85-program-incomplete-without-debugging-line
      *> rules: [1985-SR-VI.7.3-p2]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the debugging line that holds the only statement
      *>    of the IF statement and the end of that IF statement"}
      *> control: r85-program-incomplete-without-debugging-line-control
      *> source-format: fixed
      *>---
      *> §1985:VI.7.3: "The content of a debugging line must be such
      *> that a syntactically correct program is formed with or without
      *> the debugging lines being considered as comment lines."
      *> The debugging line holds the only statement of the IF
      *> statement. Considered as a comment line it leaves an IF
      *> statement without one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85DBIF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           IF X = "A"
<<    D    DISPLAY "DEBUGGING LINE"
<<         END-IF.
           DISPLAY "END".
           STOP RUN.
