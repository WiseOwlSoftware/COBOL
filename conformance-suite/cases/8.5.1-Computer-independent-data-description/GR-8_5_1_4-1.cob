      *>--- conformance-case
      *> id: GR-8_5_1_4-1
      *> rules: [GR-8.5.1.4-1, GR-8.5.1.4-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.4 GR1 (Computer independent data description). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The literals are hexadecimal, so the test does not rest on how
      *> the source file encodes a character: NX"0065" is e and
      *> NX"0301" the combining acute accent, together one composite
      *> sequence and two character positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMBSEQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TWO PIC N(2).
       01 WS-ONE PIC N(1).
       01 WS-LEN PIC 9.
       01  WS-LEN-E PIC X.
       PROCEDURE DIVISION.
           MOVE NX"00650301" TO WS-TWO
           MOVE FUNCTION LENGTH(NX"00650301") TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY "LEN " WS-LEN-E
           IF WS-TWO(1:1) = NX"0065"
               DISPLAY "POS1 BASE"
           ELSE
               DISPLAY "POS1 OTHER"
           END-IF
           IF WS-TWO(2:1) = NX"0301"
               DISPLAY "POS2 COMBINING"
           ELSE
               DISPLAY "POS2 OTHER"
           END-IF
           MOVE NX"00650301" TO WS-ONE
           IF WS-ONE = NX"0065"
               DISPLAY "ONE BASE"
           ELSE
               DISPLAY "ONE OTHER"
           END-IF
           STOP RUN.
