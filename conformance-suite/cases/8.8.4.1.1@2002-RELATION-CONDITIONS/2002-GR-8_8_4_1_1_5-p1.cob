      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_5-p1
      *> rules: [2002-GR-8.8.4.1.1.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.5 p1 (Relation conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-AN PIC X(3) VALUE "ABC".
       01 WS-NA PIC N(5) VALUE N"ABC".
       PROCEDURE DIVISION.
           IF WS-AN = WS-NA
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF WS-AN < N"ABD"
               DISPLAY "LESS"
           ELSE
               DISPLAY "NOT LESS"
           END-IF
           STOP RUN.
