      *>--- conformance-case
      *> id: 2002-AR-15_45_2-1
      *> rules: [2002-AR-15.45.2-1, 2014-RV-15.6-T22.47,
      *>    2014-AR-15.53.2-1, 2014-RV-15.53.3-1, 2002-RV-15.5-T22.40,
      *>    RV-15.57.4-1, 2002-RV-15.45.3-1, AR-15.57.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.45.2 AR1 (LOWER-CASE function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:15.57.4 RV1: only the uppercase letters are replaced; the
      *> digits of AB12CD and the lowercase letters of MiXeD stay.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ALPHA PIC A(5) VALUE "HELLO".
       01 WS-ANUM  PIC X(6) VALUE "AB12CD".
       01 WS-ONE   PIC X VALUE "Q".
       01 WS-NAT   PIC N(3) VALUE N"XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FUNCTION LOWER-CASE(WS-ALPHA)
           DISPLAY FUNCTION LOWER-CASE(WS-ANUM)
           DISPLAY FUNCTION LOWER-CASE(WS-ONE)
           DISPLAY FUNCTION LOWER-CASE("MiXeD")
           IF FUNCTION LOWER-CASE(WS-NAT) = N"xyz"
               DISPLAY "NAT OK"
           ELSE
               DISPLAY "NAT BAD"
           END-IF
           STOP RUN.
