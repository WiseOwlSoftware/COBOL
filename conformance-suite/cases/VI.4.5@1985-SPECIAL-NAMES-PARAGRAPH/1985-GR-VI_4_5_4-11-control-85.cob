      *>--- conformance-case
      *> id: 1985-GR-VI_4_5_4-11-control-85
      *> rules: [1985-GR-VI.4.5.4-11]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR11 of the literal of the CURRENCY SIGN clause:
      *> "The literal must be nonnumeric and is limited to a single
      *> character. It may be any character from the computer's
      *> character set except one of the following:" a. digits; b. the
      *> uppercase letters A, B, C, D, P, R, S, V, X, Z, the lowercase
      *> letters a through z, or the space; c. the special characters *
      *> + - , . ; ( ) " = /.
      *> Here the literal is "#", a character that stands in none of the
      *> lists. Its picture ##9, a floating position and two digits,
      *> shows 12 as "#12".
      *> The control of the tests 1985-GR-VI_4_5_4-11-*-85 that write
      *> another literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P11CTL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "#".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 12.
       01  E PIC ##9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N TO E.
           DISPLAY "E" E.
           STOP RUN.
