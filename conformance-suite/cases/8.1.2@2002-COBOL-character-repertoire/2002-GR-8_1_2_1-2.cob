      *>--- conformance-case
      *> id: 2002-GR-8_1_2_1-2
      *> rules: [2002-GR-8.1.2.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.2.1 GR2 (COBOL character repertoire). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR2: the implementor shall specify the control
      *> functions or other mechanism for distinguishing alphanumeric
      *> characters from national characters; what the text leaves to
      *> the implementor, which this test does not show: GR2 leaves to
      *> the implementor the encoding mix, the control functions and the
      *> mechanism that tells alphanumeric from national characters.
      *> Only acceptance of a source with both literal kinds is
      *> portable. The test also DISPLAYs unedited numerics; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPCHK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9 VALUE 0.
       01 W-N PIC 9 VALUE 0.
       01 E-A PIC Z9.
       01 E-N PIC Z9.
       01 W-T PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH("XYZ") TO W-A
           MOVE FUNCTION LENGTH(N"AB") TO W-N
           MOVE W-A TO E-A
           MOVE W-N TO E-N
           DISPLAY W-T
           DISPLAY E-A
           DISPLAY E-N
           STOP RUN.
