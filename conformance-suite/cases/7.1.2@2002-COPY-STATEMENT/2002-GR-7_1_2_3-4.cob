      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-4
      *> rules: [2002-GR-7.1.2.3-4]
      *> accept: [2002]
      *> files: [CPYSUPA.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR4 (COPY statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Since SUPPRESS affects only the compilation listing, what
      *> observable outcome in an accepted program's run could show it
      *> was implemented correctly? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYSUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CPYSUPA SUPPRESS.
       01 WS-C PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
           DISPLAY WS-A
           DISPLAY WS-B
           DISPLAY WS-C
           STOP RUN.
