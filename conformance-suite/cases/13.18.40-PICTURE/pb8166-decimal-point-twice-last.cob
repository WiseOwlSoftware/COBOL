      *>--- conformance-case
      *> id: pb8166-decimal-point-twice-last
      *> rules: [SR-13.18.40.3-12, 2014-SR-13.18.40.2-9,
      *>    2002-SR-13.16.38.2-10]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb8166_decimal_point_last
      *> source-format: fixed
      *>---
      *> kb/Work PB8166. Without DECIMAL-POINT IS COMMA the period is
      *> the decimal point, and ISO 2014 13.18.40.2 SR9 (2002 13.16.38.2
      *> SR10, 2023 13.18.40.3 SR12; 1985 VI.5.9.4 GR7) allows it once:
      *> of three periods the last is the separator period and the
      *> character-string is 9.. with two.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8166DT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A  PIC 9...
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO A.
           DISPLAY "[" A "]".
           STOP RUN.
