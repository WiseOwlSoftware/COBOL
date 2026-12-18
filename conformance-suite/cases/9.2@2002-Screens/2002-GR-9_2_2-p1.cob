      *>--- conformance-case
      *> id: 2002-GR-9_2_2-p1
      *> rules: [2002-GR-9.2.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.2 p1 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Without terminal input, what observable outcome could show a
      *> function key number being returned to the run unit, and which
      *> number belongs to which key (implementor-defined?) Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FKEYNUM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CRT          PIC X(3).
       01  WS-KEY-NUM      PIC 99 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "1" TO WS-CRT(1:1)
           MOVE WS-KEY-NUM TO WS-CRT(2:2)
           DISPLAY "KEY TYPE " WS-CRT(1:1)
           DISPLAY "KEY NUMBER " WS-CRT(2:2)
           DISPLAY "STATUS LENGTH " FUNCTION LENGTH(WS-CRT)
           STOP RUN.
