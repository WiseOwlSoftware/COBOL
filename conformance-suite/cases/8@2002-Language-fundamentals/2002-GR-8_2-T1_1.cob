      *>--- conformance-case
      *> id: 2002-GR-8_2-T1_1
      *> rules: [2002-GR-8.2-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 Table 1 row 1 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Since the 2002 text leaves the locale
      *> in effect and its LC_COLLATE ordering to the operating
      *> environment, what program output, if any, does this row alone
      *> decide? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(4) VALUE "AB".
       01 WS-B PIC X(2) VALUE "AB".
       01 WS-C PIC X(4) VALUE "AB  ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-A = WS-B
               DISPLAY "PAD-EQUAL"
           ELSE
               DISPLAY "PAD-UNEQUAL"
           END-IF
           IF WS-A = WS-C
               DISPLAY "SAME-EQUAL"
           ELSE
               DISPLAY "SAME-UNEQUAL"
           END-IF
           IF WS-B NOT < WS-A AND WS-B NOT > WS-A
               DISPLAY "NOT-ORDERED"
           ELSE
               DISPLAY "ORDERED"
           END-IF
           STOP RUN.
