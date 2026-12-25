      *>--- conformance-case
      *> id: screen_name_qualified_by_a_screen_name
      *> rules: [2002-FMT-8.4.1.1.1, 2014-FMT-8.4.1.1.1, FMT-8.4.2.2.2]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:8.4.1.1.1, format 5: a screen-name is followed by IN or
      *> OF and a screen-name.
      *> FLD is an item of both screens and is named with its qualifier
      *> in ACCEPT and in DISPLAY statements. The statements are not
      *> executed, so the program needs no terminal: a compiler that
      *> supports the screen section and refuses the qualifier refuses
      *> the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRQUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       SCREEN SECTION.
       01 S1.
          05 FLD LINE 1 COLUMN 1 PIC X USING W.
       01 S2.
          05 FLD LINE 2 COLUMN 1 PIC X USING W.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = "Y"
               DISPLAY FLD OF S1
               DISPLAY FLD IN S2
               ACCEPT FLD IN S1
               ACCEPT FLD OF S2
           END-IF
           DISPLAY "ACCEPTED"
           STOP RUN.
