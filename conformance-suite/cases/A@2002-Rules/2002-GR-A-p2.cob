      *>--- conformance-case
      *> id: 2002-GR-A-p2
      *> rules: [2002-GR-A-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A p2 (?). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. UNDECIDED: the confirmation pass
      *> asked whether the text decides the outcome: If an
      *> implementation does not provide the optional communications
      *> facility, must a program with a COMMUNICATION SECTION or CD be
      *> refused or flagged, or is its treatment implementor-defined?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. NOCOMM.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-MSG PIC X(10) VALUE SPACES.
000600 01 WS-NUM PIC 9(3) VALUE 7.
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900     MOVE "NO CD USED" TO WS-MSG
001000     ADD 5 TO WS-NUM
001100     DISPLAY WS-MSG
001200     DISPLAY WS-NUM
001300     STOP RUN.
