      *>--- conformance-case
      *> id: 1985-GR-VI_4_5_4-11-special-parenthesis-85
      *> rules: [1985-GR-VI.4.5.4-11]
      *> flag: {kind: syntax, at: [85], why: "the literal is read in the
      *>    clause"}
      *> control: 1985-GR-VI_4_5_4-11-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR11 of the literal of the CURRENCY SIGN clause:
      *> "It may be any character from the computer's character set
      *> except one of the following:" a. digits; b. the uppercase
      *> letters A, B, C, D, P, R, S, V, X, Z, the lowercase letters a
      *> through z, or the space; c. the special characters * + - , . ;
      *> ( ) " = /. The literal of the marked clause is the special
      *> character (. No PICTURE clause uses it, so nothing else is
      *> wrong. A compiler whose list lacks it accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A06CULP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS "(".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 999 VALUE 12.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N" N.
           STOP RUN.
