      *>--- conformance-case
      *> id: 2002-RV-15_14-p1
      *> rules: [2002-RV-15.14-p1, 2014-RV-15.15-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.14 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"B" N"A".
       PROCEDURE DIVISION.
           IF FUNCTION CHAR-NATIONAL
                 (FUNCTION ORD(N"A")) = N"A"
               DISPLAY "SAME CHAR"
           ELSE
               DISPLAY "WRONG CHAR"
           END-IF
           IF FUNCTION LENGTH
                 (FUNCTION CHAR-NATIONAL
                    (FUNCTION ORD(N"B"))) = 1
               DISPLAY "ONE CHAR"
           ELSE
               DISPLAY "WRONG LENGTH"
           END-IF
           STOP RUN.
