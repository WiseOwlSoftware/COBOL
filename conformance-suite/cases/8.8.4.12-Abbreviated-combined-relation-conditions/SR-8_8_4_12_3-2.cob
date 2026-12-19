      *>--- conformance-case
      *> id: SR-8_8_4_12_3-2
      *> rules: [SR-8.8.4.12.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.12.3 SR2 (Abbreviated combined relation
      *> conditions). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> 2023 hand audit of the WEAK drafts (checked against the 2023
      *> text, §2023:8.8.4.12.4 GR1) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABBRCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 5.
       01 B PIC 99 VALUE 1.
       01 C PIC 99 VALUE 3.
       01 D PIC 99 VALUE 10.
       PROCEDURE DIVISION.
           IF A > B AND NOT C
               DISPLAY "T1 TRUE"
           ELSE
               DISPLAY "T1 FALSE"
           END-IF
           IF A > B AND NOT < D OR C
               DISPLAY "T2 TRUE"
           ELSE
               DISPLAY "T2 FALSE"
           END-IF
           STOP RUN.
