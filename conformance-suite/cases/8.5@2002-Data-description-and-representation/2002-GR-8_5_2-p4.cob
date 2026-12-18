      *>--- conformance-case
      *> id: 2002-GR-8_5_2-p4
      *> rules: [2002-GR-8.5.2-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2 p4 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CATCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-AN   PIC X(3)    VALUE "123".
       01 WS-NUM  PIC 9(3)    VALUE 123.
       01 WS-ALP  PIC A(3)    VALUE "ABC".
       01 WS-NE   PIC ZZ9.99.
       01 WS-X6   PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-AN IS NUMERIC
              DISPLAY "AN NUMERIC"
           ELSE
              DISPLAY "AN NOT NUMERIC"
           END-IF
           IF WS-NUM IS NUMERIC
              DISPLAY "NUM NUMERIC"
           ELSE
              DISPLAY "NUM NOT NUMERIC"
           END-IF
           IF WS-ALP IS ALPHABETIC
              DISPLAY "ALP ALPHABETIC"
           ELSE
              DISPLAY "ALP NOT ALPHABETIC"
           END-IF
           MOVE 5 TO WS-NE
           MOVE WS-NE TO WS-X6
           DISPLAY "[" WS-X6 "]"
           STOP RUN.
