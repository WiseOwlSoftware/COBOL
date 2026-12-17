      *>--- conformance-case
      *> id: 2002-SR-13_16_43_2-1
      *> rules: [2002-SR-13.16.43.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR1 (RENAMES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 FA PIC X(2) VALUE "AB".
          05 FB PIC X(2) VALUE "CD".
          05 FC PIC X(2) VALUE "EF".
       66 R1 RENAMES FA THRU FB.
       66 R2 RENAMES FB THRU FC.
       66 R3 RENAMES FC.
       PROCEDURE DIVISION.
           DISPLAY R1.
           DISPLAY R2.
           DISPLAY R3.
           STOP RUN.
