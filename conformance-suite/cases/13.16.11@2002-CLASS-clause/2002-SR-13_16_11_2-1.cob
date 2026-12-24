      *>--- conformance-case
      *> id: 2002-SR-13_16_11_2-1
      *> rules: [2002-SR-13.16.11.2-1, 2014-SR-13.18.11.2-1]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.11.2 SR1 (CLASS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXDIG IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(4) CLASS IS HEXDIG VALUE "1A9F".
       01 WS-A PIC A(3) CLASS IS HEXDIG VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY WS-X
           DISPLAY WS-A
           STOP RUN.
