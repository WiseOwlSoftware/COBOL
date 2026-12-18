      *>--- conformance-case
      *> id: 2002-GR-8_1_2_1-2
      *> rules: [2002-GR-8.1.2.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.2.1 GR2 (COBOL character repertoire). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: Which control functions or other mechanism does
      *> the implementor specify to tell alphanumeric from national
      *> characters, or one encoding from another, in a compilation
      *> group? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPCHK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9.
       01 W-N PIC 9.
       01 W-T PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH("XYZ") TO W-A
           MOVE FUNCTION LENGTH(N"AB") TO W-N
           DISPLAY W-T
           DISPLAY W-A
           DISPLAY W-N
           STOP RUN.
