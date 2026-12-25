      *>--- conformance-case
      *> id: GR-14_6_9_2-2
      *> rules: [GR-14.6.9.2-2, 2014-GR-8.5.1.6.3.5-p1, GR-14.6.9.1-p1,
      *>    2014-GR-8.5.1.6.3.5.1-2, GR-14.6.9.2-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.6.9.2 GR2 (Operations on dynamic-capacity tables). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (corrected against the 2023 text, §2023:14.6.9.2
      *> GR2) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNMOVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GA.
           05  TA OCCURS DYNAMIC FROM 0 TO 10 PIC X(3).
       01  GB.
           05  TB OCCURS 3 PIC X(3).
       PROCEDURE DIVISION.
           MOVE "AAA" TO TA(1)
           MOVE "BBB" TO TA(2)
           MOVE "XXX" TO TB(1)
           MOVE "YYY" TO TB(2)
           MOVE "ZZZ" TO TB(3)
           MOVE GA TO GB
           DISPLAY "[" TB(1) "]"
           DISPLAY "[" TB(2) "]"
           DISPLAY "[" TB(3) "]"
           STOP RUN.
