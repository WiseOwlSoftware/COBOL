      *>--- conformance-case
      *> id: 2002-AR-15_2-8
      *> rules: [2002-AR-15.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.2 AR8 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAT  PIC N(5) USAGE NATIONAL VALUE N"HELLO".
       01  WS-NG   GROUP-USAGE NATIONAL.
           05  WS-A  PIC N(2) VALUE N"AB".
           05  WS-B  PIC N(3) VALUE N"CDE".
       PROCEDURE DIVISION.
           IF FUNCTION DISPLAY-OF (N"XYZ") = "XYZ"
               DISPLAY "LITERAL XYZ"
           END-IF
           IF FUNCTION DISPLAY-OF (WS-NAT) = "HELLO"
               DISPLAY "ITEM HELLO"
           END-IF
           IF FUNCTION DISPLAY-OF (WS-NG) = "ABCDE"
               DISPLAY "GROUP ABCDE"
           END-IF
           IF FUNCTION LENGTH (WS-NG) = 5
               DISPLAY "GROUP SIZE 5"
           END-IF
           STOP RUN.
