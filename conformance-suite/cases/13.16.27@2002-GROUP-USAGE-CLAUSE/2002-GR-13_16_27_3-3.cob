      *>--- conformance-case
      *> id: 2002-GR-13_16_27_3-3
      *> rules: [GR-13.18.29.4-3, 2002-GR-13.16.27.3-3,
      *>    2014-GR-13.18.29.3-3, GR-8.5.2.5-3, 2014-GR-8.5.2.4-3,
      *>    2002-GR-8.5.2.4-3, GR-8.5.2.10-3, 2014-GR-8.5.2.8-3,
      *>    2002-GR-8.5.2.7-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.27.3 GR3 (GROUP-USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.29.4 GR3 keeps the rule: GRP is an alphanumeric
      *> group, so "12" is left justified in it. Fails if the group
      *> takes the class of its numeric item.
      *> GN and GB have a USAGE clause, which is no GROUP-USAGE clause,
      *> so they are alphanumeric groups too, and LENGTH gives the
      *> number of their alphanumeric character positions: not 3 for
      *> three national characters, not 16 for sixteen bits. A national
      *> group has 3 national positions, a bit group 16 boolean ones
      *> (GR1, GR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUSAGE1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 G-NUM PIC 9(4).
       01 GN USAGE NATIONAL.
          05 GN1 PIC N(3).
       01 GB USAGE BIT.
          05 GB1 PIC 1(8).
          05 GB2 PIC 1(8).
       PROCEDURE DIVISION.
           MOVE "12" TO GRP
           DISPLAY "[" GRP "]"
           IF FUNCTION LENGTH (GN) = 3
               DISPLAY "GN IS NATIONAL"
           ELSE
               DISPLAY "GN IS ALPHANUMERIC"
           END-IF
           IF FUNCTION LENGTH (GB) = 16
               DISPLAY "GB IS BIT"
           ELSE
               DISPLAY "GB IS ALPHANUMERIC"
           END-IF
           STOP RUN.
