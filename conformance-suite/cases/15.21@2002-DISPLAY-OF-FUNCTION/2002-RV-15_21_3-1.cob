      *>--- conformance-case
      *> id: 2002-RV-15_21_3-1
      *> rules: [2002-RV-15.21.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.21.3 RV1 (DISPLAY-OF function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Under 2002 DISPLAY-OF, must national characters of the
      *> COBOL basic set (e.g. N"H") map to the same alphanumeric
      *> characters ("H")? Or is even that mapping wholly
      *> implementor-defined? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAT PIC N(5) VALUE N"HELLO".
       01 WS-ALN PIC X(5).
       PROCEDURE DIVISION.
           MOVE FUNCTION DISPLAY-OF(WS-NAT) TO WS-ALN
           DISPLAY WS-ALN
           IF FUNCTION DISPLAY-OF(WS-NAT) = "HELLO"
               DISPLAY "MATCH"
           ELSE
               DISPLAY "NOMATCH"
           END-IF
           STOP RUN.
