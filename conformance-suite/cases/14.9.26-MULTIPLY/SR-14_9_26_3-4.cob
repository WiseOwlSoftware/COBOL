      *>--- conformance-case
      *> id: SR-14_9_26_3-4
      *> rules: [SR-14.9.26.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.26.3 SR4 (MULTIPLY statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.26.3 SR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 12.
       01 B PIC 9(3) VALUE 34.
       01 C PIC 9(6) VALUE 0.
       01 D PIC 9(4)V99 VALUE 0.
       01 ED PIC 9999.99.
       01 E PIC 9(5) VALUE 7.
       01  C-E PIC ZZZZZ9.
       01  E-E PIC ZZZZ9.
       PROCEDURE DIVISION.
           MULTIPLY A BY B GIVING C D
           MOVE C TO C-E
           DISPLAY C-E
           MOVE D TO ED
           DISPLAY ED
           MULTIPLY A BY E
           MOVE E TO E-E
           DISPLAY E-E
           STOP RUN.
