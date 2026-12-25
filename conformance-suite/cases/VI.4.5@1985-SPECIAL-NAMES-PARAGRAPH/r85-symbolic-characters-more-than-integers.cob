      *>--- conformance-case
      *> id: r85-symbolic-characters-more-than-integers
      *> rules: [1985-SR-VI.4.5.3-9]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-symbolic-characters-more-than-integers-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR9: "There must be a one-to-one correspondence
      *> between occurrences of symbolic-characters-1 and occurrences
      *> of integer-1." Two symbolic-characters stand before one
      *> integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAYF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SYMBOLIC CHARACTERS SYM-A SYM-B ARE 66.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
