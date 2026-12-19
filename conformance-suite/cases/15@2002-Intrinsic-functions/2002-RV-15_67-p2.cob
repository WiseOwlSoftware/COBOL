      *>--- conformance-case
      *> id: 2002-RV-15_67-p2
      *> rules: [2002-RV-15.67-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.67 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 15.67 p2 'The type of this function is numeric' governs SIN,
      *> but the test uses REM and DISPLAYs unedited numeric items,
      *> whose device form the implementor decides; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC S9V99.
       01 E1 PIC -9.99.
       PROCEDURE DIVISION.
           COMPUTE R1 ROUNDED = FUNCTION SIN(-1)
           MOVE R1 TO E1
           DISPLAY E1
           COMPUTE R1 ROUNDED = FUNCTION SIN(0) + 1
           MOVE R1 TO E1
           DISPLAY E1
           STOP RUN.
