      *>--- conformance-case
      *> id: 2002-DOC-B_1-124
      *> rules: [2002-DOC-B.1-124]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:B.1 (Reference format (meaning of lines and character
      *> positions in free-form and fixed-form format)). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Its
      *> expected outcome rests on the implementor's determination
      *> DOC-A.1-157 (a tab advances to the next stop 1, 9, 17, ...),
      *> not on the rule alone. Placed from written and run by
      *> inventory-2002 w4 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTAB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. WOX WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
      D	DISPLAY FUNCTION LENGTH("A	B")
        DISPLAY FUNCTION LENGTH("A	B")
       DISPLAY "END"
       STOP RUN.
