      *>--- conformance-case
      *> id: computer-name-of-31-characters-85
      *> rules: [1985-SR-IV.4.2.2.1-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: computer-name-of-31-characters-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1 p1: "A COBOL word is a character-string of not
      *> more than 30 characters which forms a user-defined word, a
      *> system-name, a reserved word, or a function-name."
      *> The computer-name, a system-name, has 31 characters. Fails if
      *> the length is checked of user-defined words only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNAME31.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
<<     SOURCE-COMPUTER. A23456789-123456789-123456789AB.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
