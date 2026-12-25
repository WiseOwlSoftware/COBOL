      *>--- conformance-case
      *> id: 1985-GR-VI_6_3_1_1_2-1
      *> rules: [1985-GR-VI.6.3.1.1.2-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1.2 GR1 (Relation Condition). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 5: the sign of SE is not separate, and the move does not send
      *> it, so SE is "012". 6: the literal -12 is moved to an item of
      *> its two digits, "12", equal to "12 ". 7: the literal 12 is
      *> "12 " beside "012", not equal; a comparison of numbers would
      *> say equal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NUM PIC 9(3) VALUE 12.
       01  SN  PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER
               VALUE -12.
       01  A4  PIC X(4) VALUE "-012".
       01  SE  PIC S9(3) VALUE -12.
       01  A3  PIC X(3) VALUE "12".
       01  B3  PIC X(3) VALUE "012".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF NUM = "012"
               DISPLAY "EQUAL-1"
           ELSE
               DISPLAY "NOT-EQUAL-1".
           IF NUM = "12"
               DISPLAY "EQUAL-2"
           ELSE
               DISPLAY "NOT-EQUAL-2".
           IF SN = "012"
               DISPLAY "EQUAL-3"
           ELSE
               DISPLAY "NOT-EQUAL-3".
           IF SN = A4
               DISPLAY "EQUAL-4"
           ELSE
               DISPLAY "NOT-EQUAL-4".
           IF SE = "012"
               DISPLAY "EQUAL-5"
           ELSE
               DISPLAY "NOT-EQUAL-5".
           IF A3 = -12
               DISPLAY "EQUAL-6"
           ELSE
               DISPLAY "NOT-EQUAL-6".
           IF B3 = 12
               DISPLAY "EQUAL-7"
           ELSE
               DISPLAY "NOT-EQUAL-7".
           STOP RUN.
