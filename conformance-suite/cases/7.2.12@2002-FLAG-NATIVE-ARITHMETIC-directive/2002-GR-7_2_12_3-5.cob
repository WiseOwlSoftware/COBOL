      *>--- conformance-case
      *> id: 2002-GR-7_2_12_3-5
      *> rules: [2002-GR-7.2.12.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.12.3 GR5 (FLAG-NATIVE-ARITHMETIC directive). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Does the 2002 standard make flagging
      *> of ARITHMETIC IS NATIVE observable in a program's results,
      *> beyond an implementor-defined compile-time message, so default
      *> off can be witnessed? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLAGNAT.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(4) VALUE 2.
       01 WS-B PIC 9(4) VALUE 3.
       01 WS-C PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           ADD WS-A TO WS-B GIVING WS-C
           DISPLAY "NATIVE ARITHMETIC NOT FLAGGED"
           DISPLAY "END"
           STOP RUN.
