      *>--- conformance-case
      *> id: 2002-SR-13_16_16_2-2
      *> rules: [2002-SR-13.16.16.2-2, 2014-SR-13.18.17.2-2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.16.2 SR2 (DEFAULT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR1:
      *> "The DEFAULT clause is ignored during the execution of any
      *> statement other than a VALIDATE statement." INITIALIZE TO
      *> DEFAULT cannot yield 042/ABCD; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC         PIC X(4) VALUE "ABCD".
       01 WS-DN          PIC 9(3) VALUE 0.
       01 WS-DT          PIC X(4) VALUE "WXYZ".
       01 WS-ED          PIC ZZ9.
       01 WS-G.
          05 WS-NUM      PIC 9(3) DEFAULT 42 DESTINATION WS-DN.
       01 WS-TXT         PIC X(4) VALUE SPACES
                         DEFAULT WS-SRC DESTINATION WS-DT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO WS-G
           VALIDATE WS-NUM
           VALIDATE WS-TXT
           MOVE WS-DN TO WS-ED
           DISPLAY WS-ED
           DISPLAY WS-DT
           DISPLAY "<" WS-TXT ">"
           STOP RUN.
