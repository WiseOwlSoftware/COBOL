      *>--- conformance-case
      *> id: GR-8_8_4_2_1-11
      *> rules: [GR-8.8.4.2.1-11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.1 GR11 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "ABCD".
       01 Y PIC X(4) VALUE "EFGH".
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 P3 USAGE POINTER.
       PROCEDURE DIVISION.
           SET P1 TO ADDRESS OF X
           SET P2 TO ADDRESS OF X
           SET P3 TO NULL
           IF P1 = P2
               DISPLAY "SAME-ADDR EQUAL"
           ELSE
               DISPLAY "SAME-ADDR UNEQUAL"
           END-IF
           IF P1 NOT = P3
               DISPLAY "ADDR VS NULL UNEQUAL"
           ELSE
               DISPLAY "ADDR VS NULL EQUAL"
           END-IF
           SET P2 TO ADDRESS OF Y
           IF P1 = P2
               DISPLAY "DIFF-ADDR EQUAL"
           ELSE
               DISPLAY "DIFF-ADDR UNEQUAL"
           END-IF
           IF P3 = NULL
               DISPLAY "NULL EQUAL"
           ELSE
               DISPLAY "NULL UNEQUAL"
           END-IF
           STOP RUN.
