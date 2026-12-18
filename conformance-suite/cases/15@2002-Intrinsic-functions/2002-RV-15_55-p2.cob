      *>--- conformance-case
      *> id: 2002-RV-15_55-p2
      *> rules: [2002-RV-15.55-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.55 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC 9V9999.
       01 E1 PIC 9.9999.
       01 R2 PIC 999V99.
       01 E2 PIC 999.99.
       PROCEDURE DIVISION.
           COMPUTE R1 = FUNCTION PI * 1
           MOVE R1 TO E1
           DISPLAY E1
           COMPUTE R2 = FUNCTION PRESENT-VALUE (1 200) + 1
           MOVE R2 TO E2
           DISPLAY E2
           COMPUTE R2 = FUNCTION NUMVAL ("12.5") + 1
           MOVE R2 TO E2
           DISPLAY E2
           COMPUTE R2 = FUNCTION NUMVAL-C ("$10.25") * 2
           MOVE R2 TO E2
           DISPLAY E2
           COMPUTE R2 = FUNCTION NUMVAL-F ("1.5E+1") + 0
           MOVE R2 TO E2
           DISPLAY E2
           STOP RUN.
