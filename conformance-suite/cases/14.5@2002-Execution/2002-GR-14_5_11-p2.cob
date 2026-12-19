      *>--- conformance-case
      *> id: 2002-GR-14_5_11-p2
      *> rules: [2002-GR-14.5.11-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.11 p2 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 14.5.11
      *> p2: the operating system shall indicate an abnormal termination
      *> of the run unit if such a capability exists within the
      *> operating system; what the text leaves to the implementor,
      *> which this test does not show: 'if such a capability exists
      *> within the operating system': whether and how abnormal
      *> termination is indicated depends on the processor, so no
      *> portable output can show it. Only a normal run is portable;
      *> DISPLAY WS-X also breaks the numeric rule (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-31); by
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
           IF WS-X = 9
               DISPLAY "WS-X UNCHANGED"
           ELSE
               DISPLAY "WS-X CHANGED"
           END-IF
           DISPLAY "NORMAL END"
           STOP RUN.
