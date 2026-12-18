      *>--- conformance-case
      *> id: 2002-GR-D_2_2-p1
      *> rules: [2002-GR-D.2.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:D.2.2 p1 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. UNDECIDED: the confirmation pass
      *> asked whether the text decides the outcome: In what context
      *> does D.2.2 make ı≡i and ς≡σ equivalent (user-defined word
      *> matching or UPPER-/LOWER-CASE), and must a 2002 implementation
      *> accept these characters in words at all? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FOLDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ITEM PIC X(4) VALUE "miss".
       01 WS-UP   PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION UPPER-CASE(ws-item) TO ws-up
           DISPLAY Ws-Up
           MOVE FUNCTION LOWER-CASE(WS-UP) TO WS-ITEM
           DISPLAY ws-item
           IF FUNCTION UPPER-CASE("i") = "I"
              DISPLAY "FOLD OK"
           ELSE
              DISPLAY "FOLD BAD"
           END-IF
           STOP RUN.
