      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-T12_4-legal
      *> rules: [2002-SR-13.16.38.5-T12.4]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.5 Table 12 row 4: "+ | | | | |"
      *> §2002:13.16.38.5 p9: "An 'x' at an intersection indicates that
      *> the symbol at the top of the column may precede (but not
      *> necessarily immediately) in character-string-1 the symbol at
      *> the left of the row." The row of + has no x, so no symbol may
      *> precede it. The legal side: a picture with the LOCALE phrase
      *> that has + as its first symbol is accepted. A compiler that
      *> refuses it fails. The tests 2002-SR-13_16_38_5-T12_4-2 and
      *> 2002-SR-13_16_38_5-T12_4-3 hold the refusals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICPLUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC     PIC S9(3) VALUE -45.
       01 WS-ED      PIC +9(5) LOCALE SIZE 12.
       PROCEDURE DIVISION.
           MOVE WS-SRC TO WS-ED
           DISPLAY "LOCALE PICTURE WITH LEADING + ACCEPTED"
           STOP RUN.
