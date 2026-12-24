      *>--- conformance-case
      *> id: 2002-RV-15_41-p2-legal-2
      *> rules: [2002-RV-15.41-p2, 2014-RV-15.48-p2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:15.41 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft: 2002-RV-15.41-p2 (§2002:15.41 p2) LOCALE-DATE is an
      *> alphanumeric function: one byte per character (not national).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4141.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 99.
       01 B PIC 99.
       01 S PIC X(40).
       PROCEDURE DIVISION.
           COMPUTE L = FUNCTION LENGTH(FUNCTION LOCALE-DATE("20021231"))
           COMPUTE B = FUNCTION BYTE-LENGTH(
                       FUNCTION LOCALE-DATE("20021231"))
           IF L = B
              DISPLAY "ALPHANUMERIC"
           ELSE
              DISPLAY "NOT ALPHANUMERIC"
           END-IF
           MOVE FUNCTION LOCALE-DATE("20021231") TO S
           IF S(1:1) NOT = SPACE
              DISPLAY "HAS CONTENT"
           END-IF
           STOP RUN.
