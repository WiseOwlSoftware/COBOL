      *>--- conformance-case
      *> id: 2002-GR-B_3-7
      *> rules: [2002-GR-B.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:B.3 GR7 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. UNDECIDED: the confirmation pass
      *> asked whether the text decides the outcome: For which devices
      *> of the operating environment is DISPLAY positioning 'not
      *> applicable', so that a conforming program could observe the
      *> operating system ignoring positioning specified or implied by
      *> DISPLAY? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POSDISP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A        PIC X(5) VALUE "HELLO".
       01  WS-N        PIC 9(3) VALUE 42.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "LINE ONE"
           DISPLAY WS-A " WORLD"
           DISPLAY "N=" WS-N
           DISPLAY "DONE"
           STOP RUN.
