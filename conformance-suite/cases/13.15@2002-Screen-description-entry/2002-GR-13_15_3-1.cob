      *>--- conformance-case
      *> id: 2002-GR-13_15_3-1
      *> rules: [2002-GR-13.15.3-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.15.3 GR1 (Screen description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR1: the clause at the lowest level of the
      *> hierarchy takes effect. Here that is FOREGROUND-COLOR 4 for
      *> SCR-F1, which is seen only when the screen is shown; the
      *> program never shows it; what the text leaves to the
      *> implementor, which this test does not show: B.3: rendition of
      *> FOREGROUND-COLOR 'is dependent upon a terminal device capable
      *> of supporting' it, and the screen section 'is dependent on the
      *> functionality of the processor'. Which color is seen is not
      *> portable. Also DISPLAY WS-CODE shows an unedited numeric
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-2); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRHIER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "HELLO".
       01 WS-CODE PIC 9 VALUE 7.
       01 WS-CODE-E PIC -9.
       SCREEN SECTION.
       01 SCR-MAIN FOREGROUND-COLOR 2 BACKGROUND-COLOR 0.
          05 SCR-GRP FOREGROUND-COLOR 3.
             10 SCR-F1 LINE 1 COLUMN 1 PIC X(5) FROM WS-NAME
                FOREGROUND-COLOR 4.
             10 SCR-F2 LINE 2 COLUMN 1 PIC 9 FROM WS-CODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-CODE TO WS-CODE-E
           DISPLAY WS-NAME
           DISPLAY WS-CODE-E
           DISPLAY "DONE"
           STOP RUN.
