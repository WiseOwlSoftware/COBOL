      *>--- conformance-case
      *> id: r85-symbolic-characters-more-than-integers-control
      *> rules: [1985-SR-VI.4.5.3-9]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR9: "There must be a one-to-one correspondence
      *> between occurrences of symbolic-characters-1 and occurrences
      *> of integer-1." The program without the violation; the control
      *> of r85-symbolic-characters-more-than-integers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAYC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-A SYM-B ARE 66 67.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
