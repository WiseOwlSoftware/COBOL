      *>--- conformance-case
      *> id: 2002-GR-8_2-T1_2
      *> rules: [2002-GR-8.2-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 Table 1 row 2 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCCTYPE2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TEXT  PIC X(5) VALUE "abcDE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FUNCTION UPPER-CASE (WS-TEXT)
           DISPLAY FUNCTION LOWER-CASE (WS-TEXT)
           IF WS-TEXT IS ALPHABETIC
               DISPLAY "ALPHA"
           ELSE
               DISPLAY "NOT ALPHA"
           END-IF
           STOP RUN.
