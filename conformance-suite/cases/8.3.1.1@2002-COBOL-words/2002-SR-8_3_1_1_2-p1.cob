      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_2-p1
      *> rules: [2002-SR-8.3.1.1.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2 p1 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> A system-name is used to communicate with the operating
      *> environment. The implementor may define rules for the formation
      *> of a system-name that add restrictions; what the text leaves to
      *> the implementor, which this test does not show: "The
      *> implementor may define rules for the formation of a system-name
      *> that add restrictions to the rules for formation of a COBOL
      *> word": which computer-names (GENERIC-COMPUTER) are accepted is
      *> open; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSNAME1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 1.
       01 WS-EDIT PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO WS-COUNT
           MOVE WS-COUNT TO WS-EDIT
           DISPLAY "COMPUTER-NAME ACCEPTED"
           DISPLAY WS-EDIT
           STOP RUN.
