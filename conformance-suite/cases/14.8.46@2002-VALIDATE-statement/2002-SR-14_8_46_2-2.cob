      *>--- conformance-case
      *> id: 2002-SR-14_8_46_2-2
      *> rules: [2002-SR-14.8.46.2-2, 2014-SR-14.9.46.2-2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:14.8.46.2 SR2 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALSR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-NUM PIC 9(3) VALUE 123.
          05 WS-TXT PIC X(3) VALUE "ABC".
       01  WS-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           VALIDATE WS-REC
           VALIDATE WS-NUM
           VALIDATE WS-TXT
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           DISPLAY WS-TXT
           DISPLAY "VALIDATE OK"
           STOP RUN.
