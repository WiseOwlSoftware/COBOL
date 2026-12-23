      *>--- conformance-case
      *> id: pb8166-comma-mode-periods-not-last
      *> rules: [SR-13.18.40.3-7, 2014-SR-13.18.40.2-7,
      *>    2002-SR-13.16.38.2-8]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb8166_comma_mode_periods_last
      *> source-format: fixed
      *>---
      *> kb/Work PB8166. ISO 2014 13.18.40.2 SR7 (1985 VI.5.9.5 GR4,
      *> 2002 13.16.38.2 SR8, 2023 13.18.40.3 SR7): a character-string
      *> whose last symbol is '.' "shall be followed immediately" by the
      *> separator period. After 9.. stands a separator comma, and
      *> another clause follows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8166NL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A  PIC 9.., USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO A.
           DISPLAY "[" A "]".
           STOP RUN.
