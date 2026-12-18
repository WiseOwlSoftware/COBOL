      *>--- conformance-case
      *> id: 2002-FMT-8_7_5_1
      *> rules: [2002-FMT-8.7.5.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.5.1 (Relational operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 7.
       PROCEDURE DIVISION.
           IF A IS NOT GREATER THAN B
               DISPLAY "01 T" ELSE DISPLAY "01 F" END-IF
           IF A IS NOT < B
               DISPLAY "02 T" ELSE DISPLAY "02 F" END-IF
           IF A IS GREATER THAN OR EQUAL TO A
               DISPLAY "03 T" ELSE DISPLAY "03 F" END-IF
           IF B IS >= A
               DISPLAY "04 T" ELSE DISPLAY "04 F" END-IF
           IF B IS LESS THAN OR EQUAL TO A
               DISPLAY "05 T" ELSE DISPLAY "05 F" END-IF
           IF A IS <= A
               DISPLAY "06 T" ELSE DISPLAY "06 F" END-IF
           IF A IS NOT EQUAL TO B
               DISPLAY "07 T" ELSE DISPLAY "07 F" END-IF
           IF A IS NOT = A
               DISPLAY "08 T" ELSE DISPLAY "08 F" END-IF
           IF A IS LESS THAN B
               DISPLAY "09 T" ELSE DISPLAY "09 F" END-IF
           IF B IS > A
               DISPLAY "10 T" ELSE DISPLAY "10 F" END-IF
           STOP RUN.
