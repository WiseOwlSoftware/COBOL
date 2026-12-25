      *>--- conformance-case
      *> id: r85-symbolic-characters-fewer-than-integers
      *> rules: [1985-SR-VI.4.5.3-9]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-symbolic-characters-fewer-than-integers-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR9: "There must be a one-to-one correspondence
      *> between occurrences of symbolic-characters-1 and occurrences
      *> of integer-1." One symbolic-character stands before two
      *> integers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAZF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SYMBOLIC CHARACTERS SYM-A IS 66 67.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
