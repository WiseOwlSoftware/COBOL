      *>--- conformance-case
      *> id: 2002-GR-14_5_11-p2
      *> rules: [2002-GR-14.5.11-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.11 p2 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> What observable form must the operating system's indication of
      *> abnormal termination take, and how does a program show it,
      *> given the capability may not exist? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABTERM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO WS-X
               ON SIZE ERROR
                   DISPLAY "SIZE ERROR HANDLED"
               NOT ON SIZE ERROR
                   DISPLAY "NO SIZE ERROR"
           END-ADD
           DISPLAY WS-X
           DISPLAY "NORMAL END"
           STOP RUN.
