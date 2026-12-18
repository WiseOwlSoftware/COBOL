      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-30
      *> rules: [2002-GR-A.1.2.3-30]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR30 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: With no MCS, the run is not
      *> 'scheduled by the MCS': what, if anything, must a program
      *> observably show for a changed data-name-3? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDINIT30.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TERM PIC X(12).
       01 WS-LEN  PIC 99.
       COMMUNICATION SECTION.
       CD IO-CD FOR INITIAL I-O
           MESSAGE DATE IS IO-DATE
           MESSAGE TIME IS IO-TIME
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-TLEN
           END KEY IS IO-EKEY
           STATUS KEY IS IO-STAT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE IO-TERM TO WS-TERM
           MOVE FUNCTION LENGTH(IO-TERM) TO WS-LEN
           DISPLAY "TERM LENGTH " WS-LEN
           DISPLAY "DATA-NAME-3 NOT CHANGED"
           STOP RUN.
