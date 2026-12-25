      *>--- conformance-case
      *> id: 2002-GR-8_5_2-p4
      *> rules: [2002-GR-8.5.2-p4, 2014-GR-8.5.2-p4, 2014-GR-8.5.2-T3.2,
      *>    2002-GR-8.5.2-T3.2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.2 p4 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: VALUE on an edited item stores the literal
      *> unedited, so WS-AE holds "ABCD ", not "AB CD"; compared with
      *> "AB CD " it is unequal, so line 3 must be AE NOT ALNUM COMPARE;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CATCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NE   PIC ZZ9.99.
       01 WS-AE   PIC XXBXX.
       01 WS-X8   PIC X(8)    VALUE "  5.00".
       01 WS-X6   PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO WS-NE
           IF WS-NE = "  5.00  "
              DISPLAY "NE ALNUM COMPARE"
           ELSE
              DISPLAY "NE NOT ALNUM COMPARE"
           END-IF
           IF WS-NE = WS-X8
              DISPLAY "NE EQ X8"
           ELSE
              DISPLAY "NE NE X8"
           END-IF
           MOVE "ABCD" TO WS-AE
           IF WS-AE = "AB CD "
              DISPLAY "AE ALNUM COMPARE"
           ELSE
              DISPLAY "AE NOT ALNUM COMPARE"
           END-IF
           MOVE WS-NE TO WS-X6
           DISPLAY "[" WS-X6 "]"
           STOP RUN.
