      *>--- conformance-case
      *> id: 2002-SR-8_4_2_3_2-2
      *> rules: [2002-SR-8.4.2.3.2-2, 2002-GR-8.4.2.1.3-1,
      *>    2014-GR-8.4.2.1.3-1, GR-8.4.3.1.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.3.2 SR2 (Reference-modification). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMODF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(10) VALUE "abcdefghij".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION UPPER-CASE(WS-TEXT)(2:3)
           DISPLAY FUNCTION REVERSE(WS-TEXT)(1:4)
           DISPLAY FUNCTION REVERSE(WS-TEXT)(7:)
      *> A national function: its argument is national.
           IF FUNCTION UPPER-CASE(N"abcd")(2:2) = N"BC"
               DISPLAY "NATIONAL"
           ELSE
               DISPLAY "NOT BC"
           END-IF
           STOP RUN.
