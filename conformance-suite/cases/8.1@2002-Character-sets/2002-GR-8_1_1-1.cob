      *>--- conformance-case
      *> id: 2002-GR-8_1_1-1
      *> rules: [2002-GR-8.1.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 GR1 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARSZ2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1      PIC 9(4).
       01  N2      PIC 9(4).
       01  N3      PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE N1 = FUNCTION BYTE-LENGTH("A")
           COMPUTE N2 = FUNCTION BYTE-LENGTH("%")
           COMPUTE N3 = FUNCTION BYTE-LENGTH("A%Z")
           IF N1 = N2
               DISPLAY "SAME BYTES FOR A AND %"
           ELSE
               DISPLAY "DIFFERENT BYTES"
           END-IF
           IF N3 = 3 * N1
               DISPLAY "THREE CHARS THREE TIMES ONE"
           ELSE
               DISPLAY "NOT PROPORTIONAL"
           END-IF
           STOP RUN.
