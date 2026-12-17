      *>--- conformance-case
      *> id: 2002-GR-10_2-p3
      *> rules: [2002-GR-10.2-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.2 p3 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       PROGRAM-ID. NOIDHDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
           DISPLAY WS-MSG.
           STOP RUN.
       END PROGRAM NOIDHDR.
