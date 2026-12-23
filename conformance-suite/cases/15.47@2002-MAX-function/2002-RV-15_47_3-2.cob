      *>--- conformance-case
      *> id: 2002-RV-15_47_3-2
      *> rules: [2002-RV-15.47.3-2, 2014-RV-15.55.3-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.47.3 RV2 (MAX function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXLEFT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION MAX("AB" "AB  " "AA") "|"
           DISPLAY FUNCTION MAX("AA" "AB  " "AB") "|"
           STOP RUN.
