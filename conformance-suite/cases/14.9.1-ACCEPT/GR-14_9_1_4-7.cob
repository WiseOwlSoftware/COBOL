      *>--- conformance-case
      *> id: GR-14_9_1_4-7
      *> rules: [GR-14.9.1.4-7, SR-8.10-T4.3, 2014-GR-14.9.1.3-7,
      *>    2014-SR-8.10-T1.80]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.1.4 GR7 (ACCEPT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCDATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D6A.
          05 YY1 PIC 99.
          05 MM1 PIC 99.
          05 DD1 PIC 99.
       01 D6B PIC X(6).
       01 D8.
          05 CC8 PIC 99.
          05 YY8 PIC 99.
          05 MM8 PIC 99.
          05 DD8 PIC 99.
       01 X8 PIC X(8).
       01 N6 PIC 9(6).
       01 SW PIC X VALUE 'N'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM UNTIL SW = 'Y'
              ACCEPT D6A FROM DATE
              ACCEPT D8 FROM DATE YYYYMMDD
              ACCEPT D6B FROM DATE
              ACCEPT X8 FROM DATE
              IF D6A = D6B AND X8(1:6) = D6B
                 MOVE 'Y' TO SW
              END-IF
           END-PERFORM
           IF X8(7:2) = SPACES AND X8(1:6) IS NUMERIC
              DISPLAY 'LEN-OK'
           ELSE
              DISPLAY 'LEN-BAD'
           END-IF
           ACCEPT N6 FROM DATE
           IF N6 IS NUMERIC
              DISPLAY 'NUM-OK'
           ELSE
              DISPLAY 'NUM-BAD'
           END-IF
           IF MM1 >= 1 AND MM1 <= 12
              DISPLAY 'MONTH-OK'
           ELSE
              DISPLAY 'MONTH-BAD'
           END-IF
           IF DD1 >= 1 AND DD1 <= 31
              DISPLAY 'DAY-OK'
           ELSE
              DISPLAY 'DAY-BAD'
           END-IF
           IF YY1 = YY8 AND MM1 = MM8 AND DD1 = DD8
              DISPLAY 'MATCH-OK'
           ELSE
              DISPLAY 'MATCH-BAD'
           END-IF
           STOP RUN.
