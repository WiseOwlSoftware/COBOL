      *>--- conformance-case
      *> id: pb8166-comma-mode-spaced-period
      *> rules: [SR-13.18.40.3-7, 2014-SR-13.18.40.2-7]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb8166_comma_mode_periods_last
      *> source-format: fixed
      *>---
      *> kb/Work PB8166. ISO 2014 13.18.40.2 SR7 and 2023 13.18.40.3
      *> SR7: the separator period follows a last symbol '.'
      *> "immediately (without an intervening separator space)". A space
      *> stands before it. COBOL-2002 admits the space (2002 F.2 item
      *> 101): see pb8166_comma_mode_spaced_period_2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8166SP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A  USAGE DISPLAY PIC 9.. .
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO A.
           DISPLAY "[" A "]".
           STOP RUN.
