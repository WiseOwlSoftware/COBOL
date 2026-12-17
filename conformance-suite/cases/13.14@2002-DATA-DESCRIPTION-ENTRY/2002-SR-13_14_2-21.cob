      *>--- conformance-case
      *> id: 2002-SR-13_14_2-21
      *> rules: [2002-SR-13.14.2-21]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR21 (Data description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FLD-A PIC X VALUE "Y".
           88  IS-OK VALUE "Y".
       01  FLD-B PIC X VALUE "N".
           88  IS-OK VALUE "Y".
       PROCEDURE DIVISION.
           IF IS-OK OF FLD-A
               DISPLAY "A-OK"
           ELSE
               DISPLAY "A-NOT"
           END-IF
           IF IS-OK OF FLD-B
               DISPLAY "B-OK"
           ELSE
               DISPLAY "B-NOT"
           END-IF
           STOP RUN.
