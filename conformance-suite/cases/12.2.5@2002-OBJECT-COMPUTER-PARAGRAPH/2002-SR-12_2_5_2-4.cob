      *>--- conformance-case
      *> id: 2002-SR-12_2_5_2-4
      *> rules: [2002-SR-12.2.5.2-4, 2014-SR-12.3.5.2-4,
      *>    SR-12.3.6.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:12.2.5.2 SR4 (OBJECT-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCPER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(12) VALUE "OBJ-COMP OK".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-MSG
           DISPLAY "DONE"
           STOP RUN.
