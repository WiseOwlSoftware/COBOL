      *>--- conformance-case
      *> id: 1985-FMT-VI_6_11_2
      *> rules: [1985-FMT-VI.6.11.2, 2014-FMT-14.9.11.1, 1985-GR-VI.6.11.4-1,
      *>    1985-GR-VI.6.11.4-6]
      *> accept: [85, 2014]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.11.2 (THE DIVIDE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 10.
       01 B PIC 99 VALUE 22.
       01 C PIC 99 VALUE 0.
       01 D PIC 99 VALUE 0.
       01 Q PIC 99 VALUE 0.
       01 R PIC 99 VALUE 0.
       01 Z PIC 9 VALUE 0.
       01  A-E PIC Z9.
       01  B-E PIC Z9.
       01  C-E PIC Z9.
       01  D-E PIC Z9.
       01  Q-E PIC Z9.
       01  R-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           DIVIDE 4 INTO A B ROUNDED
               ON SIZE ERROR DISPLAY "F1 SIZE"
               NOT ON SIZE ERROR DISPLAY "F1 OK"
           END-DIVIDE.
           MOVE A TO A-E
           MOVE B TO B-E
           DISPLAY A-E " " B-E.
           DIVIDE Z INTO A
               ON SIZE ERROR DISPLAY "F1 SIZE".
           MOVE A TO A-E
           DISPLAY A-E.
           DIVIDE A INTO 7 GIVING C ROUNDED D.
           MOVE C TO C-E
           MOVE D TO D-E
           DISPLAY C-E " " D-E.
           DIVIDE 15 BY A GIVING C D ROUNDED.
           MOVE C TO C-E
           MOVE D TO D-E
           DISPLAY C-E " " D-E.
           DIVIDE 5 INTO 17 GIVING Q REMAINDER R.
           MOVE Q TO Q-E
           MOVE R TO R-E
           DISPLAY Q-E " " R-E.
           DIVIDE 19 BY 5 GIVING Q ROUNDED REMAINDER R
               ON SIZE ERROR DISPLAY "F5 SIZE"
               NOT ON SIZE ERROR DISPLAY "F5 OK"
           END-DIVIDE.
           MOVE Q TO Q-E
           MOVE R TO R-E
           DISPLAY Q-E " " R-E.
           DIVIDE 19 BY Z GIVING Q REMAINDER R
               ON SIZE ERROR DISPLAY "F5 SIZE"
               NOT ON SIZE ERROR DISPLAY "F5 OK"
           END-DIVIDE.
           MOVE Q TO Q-E
           MOVE R TO R-E
           DISPLAY Q-E " " R-E.
           STOP RUN.
