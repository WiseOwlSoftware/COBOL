      *>--- conformance-case
      *> id: pb8166_comma_mode_spaced_period_2002
      *> rules: [2002-SR-13.16.38.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB8166. ISO 2002 F.2 item 101: "When the last symbol of
      *> a PICTURE character-string is a period or a comma, one or more
      *> spaces may precede the following separator period." Under
      *> DECIMAL-POINT IS COMMA the character-strings are Z. and Z.. and
      *> Z..., the period that a space precedes ending each entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8166S2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC Z. .
       01  B  PIC Z..   .
       01  C  PIC Z...
           .
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO A B C.
           DISPLAY "[" A "][" B "][" C "]".
           STOP RUN.
