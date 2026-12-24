      *>--- conformance-case
      *> id: 2002-RV-15_3_1-1-2
      *> rules: [2002-RV-15.3.1-1, 2014-RV-15.4.1-1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:15.3.1 RV1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EAE1.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 0.
       01 C PIC 9 VALUE 0.
       01 D PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           IF FUNCTION MEAN (A B C) = (A + B + C) / 3
               DISPLAY "MEAN3 EQUAL"
           ELSE
               DISPLAY "MEAN3 NOT EQUAL"
           END-IF
           IF FUNCTION MEAN (D B B B B B B) =
              (D + B + B + B + B + B + B) / 7
               DISPLAY "MEAN7 EQUAL"
           ELSE
               DISPLAY "MEAN7 NOT EQUAL"
           END-IF
           IF FUNCTION MEAN (A B) = (A + B) / 2
               DISPLAY "MEAN2 EQUAL"
           ELSE
               DISPLAY "MEAN2 NOT EQUAL"
           END-IF
           IF FUNCTION MIDRANGE (A B C D) =
              (FUNCTION MIN (A B C D) + FUNCTION MAX (A B C D)) / 2
               DISPLAY "MIDRANGE EQUAL"
           ELSE
               DISPLAY "MIDRANGE NOT EQUAL"
           END-IF
           IF FUNCTION MEAN (A B C) = 0.3333
               DISPLAY "COARSE EQUAL"
           ELSE
               DISPLAY "COARSE NOT EQUAL"
           END-IF
           STOP RUN.
