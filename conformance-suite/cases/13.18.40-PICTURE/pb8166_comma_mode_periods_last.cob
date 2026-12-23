      *>--- conformance-case
      *> id: pb8166_comma_mode_periods_last
      *> rules: [SR-13.18.40.3-7, 2014-SR-13.18.40.2-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB8166. The control of
      *> pb8166-comma-mode-periods-not-last and
      *> pb8166-comma-mode-spaced-period: the character-string 9.. is
      *> followed at once by the separator period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8166CL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  USAGE DISPLAY PIC 9...
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO A.
           DISPLAY "[" A "]".
           STOP RUN.
