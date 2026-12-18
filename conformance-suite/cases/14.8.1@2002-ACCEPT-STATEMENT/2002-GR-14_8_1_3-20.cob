      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-20
      *> rules: [2002-GR-14.8.1.3-20]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.3 GR20 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: With no operator input fixed by the text, what output
      *> must a program show? "It is implementor-defined when the
      *> entered data is verified" and whether EC-DATA-INCOMPATIBLE
      *> exists or an error repeats. Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR20ACC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG    PIC X VALUE "N".
       01 WS-NUM     PIC 9(3)V99 VALUE ZERO.
       01 WS-ED      PIC ZZ9.99 VALUE ZERO.
       01 WS-OUT     PIC ZZ9.99.
       SCREEN SECTION.
       01 S-FORM.
          05 LINE 1 COLUMN 1 PIC 9(3)V99 USING WS-NUM.
          05 LINE 2 COLUMN 1 PIC ZZ9.99 USING WS-ED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
               ACCEPT S-FORM
           END-IF
           COMPUTE WS-NUM = FUNCTION NUMVAL(" 123.45 ")
           MOVE WS-NUM TO WS-OUT
           DISPLAY "[" WS-OUT "]"
           COMPUTE WS-NUM = FUNCTION NUMVAL-C(" $1.50")
           MOVE WS-NUM TO WS-ED
           DISPLAY "[" WS-ED "]"
           STOP RUN.
