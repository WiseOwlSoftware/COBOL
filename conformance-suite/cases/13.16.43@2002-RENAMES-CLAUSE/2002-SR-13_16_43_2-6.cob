      *>--- conformance-case
      *> id: 2002-SR-13_16_43_2-6
      *> rules: [2002-SR-13.16.43.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR6 (RENAMES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A.
          05 GRP.
             10 F1 PIC X(2) VALUE "AB".
             10 F2 PIC X(2) VALUE "CD".
             10 F3 PIC X(2) VALUE "EF".
       66 R1 RENAMES F1 OF GRP OF REC-A THRU F2 OF REC-A.
       01 REC-B.
          05 F1 PIC X(2) VALUE "XY".
          05 F2 PIC X(2) VALUE "ZW".
       PROCEDURE DIVISION.
           DISPLAY R1.
           STOP RUN.
