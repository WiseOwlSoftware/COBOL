      *>--- conformance-case
      *> id: 2002-FMT-14_8_27_1
      *> rules: [2002-FMT-14.8.27.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.1 (PERFORM statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       01 J PIC 9.
       01  I-E PIC X.
       01  J-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
                   AFTER J FROM 1 BY 1 UNTIL J > 2
               MOVE I TO I-E
               MOVE J TO J-E
               DISPLAY I-E " " J-E
           END-PERFORM
           PERFORM P1 THRU P2 2 TIMES
           STOP RUN.
       P1.
           DISPLAY "P1".
       P2.
           DISPLAY "P2".
