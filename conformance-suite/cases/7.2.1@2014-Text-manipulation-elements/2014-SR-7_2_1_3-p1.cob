      *>--- conformance-case
      *> id: 2014-SR-7_2_1_3-p1
      *> rules: [2014-SR-7.2.1.3-p1]
      *> accept: [2014]
      *> files: [PTCOM.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.1.3 p1 (Text manipulation elements). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r27 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Comment lines and an inline comment inside pseudo-text-1 and
      *> pseudo-text-2 of REPLACE and of COPY REPLACING, with more than
      *> one space between text-words. A comment read as text-words
      *> stops the match, and the program does not compile or prints
      *> ONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTCOM.
       PROCEDURE DIVISION.
           REPLACE ==SHOW   THE *> an inline comment
      * a comment line == inside pseudo-text
                     TEXT== BY ==DISPLAY
      *> a floating comment line inside pseudo-text
                     "REPLACED"==.
           SHOW THE TEXT.
           COPY PTCOM REPLACING ==DISPLAY
      * a comment line inside pseudo-text
                "ONE"== BY ==DISPLAY *> an inline comment
                "TWO"==.
           STOP RUN.
