      *>--- conformance-case
      *> id: 2002-GR-A_2_3_3-4
      *> rules: [2002-GR-A.2.3.3-4]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.3.3 GR4 (ENABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: With no MCS or terminal configuration defined by the
      *> standard, what DISPLAYable result, such as the STATUS KEY value
      *> after ENABLE I-O TERMINAL with SYMBOLIC TERMINAL 'TERM01', does
      *> activation require? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ENBIO.
000300 DATA DIVISION.
000400 COMMUNICATION SECTION.
000500 CD TERM-CD FOR I-O
000600     STATUS KEY IS TERM-STATUS
000700     SYMBOLIC TERMINAL IS TERM-NAME.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     MOVE "TERM01" TO TERM-NAME
001100     ENABLE I-O TERMINAL TERM-CD
001200     DISPLAY "PATH FOR " TERM-NAME
001300     DISPLAY "ENABLE I-O DONE"
001400     STOP RUN.
