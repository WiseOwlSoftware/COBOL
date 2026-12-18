      *>--- conformance-case
      *> id: 2002-GR-3_1_8-3
      *> rules: [2002-GR-3.1.8-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:3.1.8 GR3 (A conforming implementation). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: When an implementation offers selectable
      *> nonstandard functionality for a required element, must standard
      *> behavior be the one in effect by default? If not, what
      *> observable outcome can a compilation group show for this rule?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONF3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N3 PIC 999.
       01 S3 PIC X(3).
       01 N5 PIC 9(5) VALUE 12345.
       PROCEDURE DIVISION.
           MOVE N5 TO N3
           DISPLAY N3
           MOVE "ABCDE" TO S3
           DISPLAY S3
           ADD 1 TO N3
           DISPLAY N3
           STOP RUN.
