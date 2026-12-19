      *>--- conformance-case
      *> id: SR-14_9_50_3-5
      *> rules: [SR-14.9.50.3-5]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.50.3 SR5 (VALIDATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.50.3 SR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALFIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-NUM PIC 9(3) VALUE 123.
          05 WS-TXT PIC X(5) VALUE "ABCDE".
       01 WS-ELEM PIC X(4) VALUE "WXYZ".
       01  WS-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           VALIDATE WS-REC
           VALIDATE WS-ELEM
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           DISPLAY WS-TXT
           DISPLAY WS-ELEM
           DISPLAY "DONE"
           STOP RUN.
