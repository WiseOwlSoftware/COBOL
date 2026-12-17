      *>--- conformance-case
      *> id: 2002-RV-15_38_3-1
      *> rules: [2002-RV-15.38.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.38.3 RV1 (INTEGER-PART function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IPART.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC -9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION INTEGER-PART (-1.5)
           DISPLAY R
           COMPUTE R = FUNCTION INTEGER-PART (1.5)
           DISPLAY R
           COMPUTE R = FUNCTION INTEGER-PART (0)
           DISPLAY R
           COMPUTE R = FUNCTION INTEGER-PART (-1.0)
           DISPLAY R
           COMPUTE R = FUNCTION INTEGER-PART (1.0)
           DISPLAY R
           COMPUTE R = FUNCTION INTEGER-PART (-2.7)
           DISPLAY R
           STOP RUN.
