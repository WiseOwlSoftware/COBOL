      *>--- conformance-case
      *> id: pb8167-semicolon-in-picture
      *> rules: [SR-13.18.40.3-2, 2014-SR-13.18.40.2-2,
      *>    2002-SR-13.16.38.2-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb8167_semicolon_separator_after_picture
      *> source-format: fixed
      *>---
      *> kb/Work PB8167. A semicolon is a separator only "immediately
      *> followed by a space" (2014 8.3.2 item 2, 2002 8.3.2 SR2, 2023
      *> 8.3.5 SR2, 1985 IV.4.2.1 SR2). A period follows this one, so it
      *> is in the character-string, and no picture symbol is a
      *> semicolon (2014 13.18.40.2 SR2, 2002 13.16.38.2 SR2, 2023
      *> 13.18.40.3 SR2, 1985 VI.5.9.3 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8167SC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A  PIC Z;.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO A.
           DISPLAY "[" A "]".
           STOP RUN.
