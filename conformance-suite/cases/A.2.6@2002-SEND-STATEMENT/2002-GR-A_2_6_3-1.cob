      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-1
      *> rules: [2002-GR-A.2.6.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR1 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> How can a conforming program observe, through DISPLAYed output,
      *> the line packing and space fill that SEND gives on a
      *> fixed-line-size communication device, given that the MCS and
      *> device are implementor-defined? Placed from the audit's draft,
      *> its confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDLINE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG       PIC X(25) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXY".
       01 PHYS-LINE PIC X(10).
       01 MSG-POS   PIC 99 VALUE 1.
       01 CHUNK-LEN PIC 99.
       PROCEDURE DIVISION.
           PERFORM UNTIL MSG-POS > 25
              COMPUTE CHUNK-LEN = FUNCTION MIN(10, 26 - MSG-POS)
              MOVE MSG(MSG-POS:CHUNK-LEN) TO PHYS-LINE
              DISPLAY "[" PHYS-LINE "]"
              ADD 10 TO MSG-POS
           END-PERFORM
           STOP RUN.
