      *>--- conformance-case
      *> id: 2002-GR-D-p1
      *> rules: [2002-GR-D-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:D p1 (?). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CASEMAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ALPHA PIC X(26) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION LOWER-CASE(ws-alpha)
           DISPLAY FUNCTION UPPER-CASE("abcdefghijklmnopqrstuvwxyz")
           STOP RUN.
