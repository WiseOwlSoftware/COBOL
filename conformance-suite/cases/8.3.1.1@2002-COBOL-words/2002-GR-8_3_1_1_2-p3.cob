      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_2-p3
      *> rules: [2002-GR-8.3.1.1.2-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2 p3 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Which device-names, feature-names and switch-names does the
      *> implementation define? Without them, how could a conforming
      *> program observe that no system-name belongs to more than one of
      *> these types? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSNAME1.
      * No device-name, feature-name or switch-name is written, so
      * no system-name here can belong to more than one type.
      * DISPLAY without UPON uses the implementor's default device.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE 'HELLO'.
       01 WS-N PIC 9(2) VALUE 42.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-A
           DISPLAY WS-N
           DISPLAY 'DONE'
           STOP RUN.
