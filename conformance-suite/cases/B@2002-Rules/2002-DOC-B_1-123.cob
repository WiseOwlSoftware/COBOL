      *>--- conformance-case
      *> id: 2002-DOC-B_1-123
      *> rules: [2002-DOC-B.1-123]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:B.1 (Reference format (control characters in a free-form
      *> line)). An output test: the program must translate and run at
      *> 2002 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Its expected outcome rests on the
      *> implementor's determination DOC-A.1-156 (only LF ends a line; a
      *> lone CR is a character), not on the rule alone. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. CRFREE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. WOX WITH DEBUGGING MODE.
DATA DIVISION.
WORKING-STORAGE SECTION.
PROCEDURE DIVISION.
    *> a comment with a lone CRDISPLAY "LEAK-COMMENT"
    DISPLAY FUNCTION LENGTH("AB")
>>D DISPLAY FUNCTION LENGTH("AB")
    DISPLAY "END"
    STOP RUN.
