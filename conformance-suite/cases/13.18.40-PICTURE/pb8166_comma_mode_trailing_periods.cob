      *>--- conformance-case
      *> id: pb8166_comma_mode_trailing_periods
      *> rules: [SR-13.18.40.3-7, SR-13.18.40.3-13, SR-8.3.5-3,
      *>    2002-SR-13.16.38.2-8, 2014-SR-13.18.40.2-7,
      *>    2014-SR-13.18.40.2-10, 1985-GR-VI.5.9.5-4, 2002-SR-8.3.2-3,
      *>    2014-SR-8.3.2-3, 2002-SR-13.16.38.2-11]
      *> accept: {from: 85}
      *> files: [pb8166cy.cpy]
      *> source-format: fixed
      *>---
      *> kb/Work PB8166. Under DECIMAL-POINT IS COMMA the period is the
      *> grouping symbol, a simple insertion symbol that may be written
      *> more than once and may end the character-string.
      *> ISO 2014 13.18.40.2 SR7 (2023 13.18.40.3 SR7, 2002 13.16.38.2
      *> SR8, 1985 VI.5.9.5 GR4): when the last symbol is ',' or '.' the
      *> PICTURE clause is the last clause, "followed immediately" by
      *> the separator period. 1985 VI.5.9.5 GR4: this gives "two
      *> consecutive periods" under DECIMAL-POINT IS COMMA. The
      *> separator period is the one a space follows (2014 8.3.2 item
      *> 3), so it is the last of the run and every period before it is
      *> a symbol. 5 is edited; each period prints itself:
      *>   A 9.     B 9.. (three periods in a row)   C 9... (four)
      *>   D 9.9..  E 9,.  (the decimal comma, then a period)
      *>   F 9(2)..  written after USAGE DISPLAY     G 9,
      *>   J 9..  in a library text, at the end of its line
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8166PD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC 9..
       01  B  PIC 9...
       01  C  PIC 9....
       01  D  PIC 9.9...
       01  E  PIC 9,..
       01  F  USAGE DISPLAY PIC 9(2)...
       01  G  PIC 9,.
           COPY pb8166cy REPLACING ==JJ== BY ==J==.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO A B C D E F G J.
           DISPLAY "[" A "][" B "][" C "][" D "][" E "]".
           DISPLAY "[" F "][" G "][" J "]".
           STOP RUN.
