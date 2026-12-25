      *>--- conformance-case
      *> id: 2002-GR-14_5_4-p2
      *> rules: [2002-GR-14.5.4-p2, 2014-GR-14.6.4-4, 2014-GR-14.6.4-p2,
      *>    2002-GR-14.5.4-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.4 p2 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  B PIC X(5) OCCURS 2 TIMES.
       01  I PIC 99.
       01  I-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "*" TO B (1)
           MOVE ALL "*" TO B (2)
           MOVE 1 TO I
           STRING "AB" DELIMITED BY SIZE
               INTO B (I) WITH POINTER I
           END-STRING
           DISPLAY B (1)
           DISPLAY B (2)
           MOVE I TO I-E
           DISPLAY I-E
           STOP RUN.
