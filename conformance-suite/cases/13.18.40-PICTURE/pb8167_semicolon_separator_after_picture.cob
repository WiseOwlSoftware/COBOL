      *>--- conformance-case
      *> id: pb8167_semicolon_separator_after_picture
      *> rules: [SR-13.18.40.3-2, 2014-SR-13.18.40.2-2,
      *>    2002-SR-13.16.38.2-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB8167. The control of pb8167-semicolon-in-picture: a
      *> semicolon followed by a space is a separator (2014 8.3.2 item
      *> 2), so the character-string is Z.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8167SS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC Z; USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO A.
           DISPLAY "[" A "]".
           STOP RUN.
