      *>--- conformance-case
      *> id: 2002-GR-13_16_16_3-1-2
      *> rules: [2002-GR-13.16.16.3-1, 2014-FMT-13.16.1,
      *>    2014-GR-13.18.17.3-1, 2014-FMT-13.18.29.1,
      *>    2014-FMT-13.18.18.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.16.3 GR1 a) and c). "In the case of a national
      *> group item, if all the item's subordinate elementary data
      *> items contain all spaces" a default is established; an
      *> elementary item of usage national that contains all spaces
      *> gets one too. DESTINATION moves the default
      *> (§2002:13.16.17.3 GR3).
      *>   G1: N(2), N(2), both national spaces: DG takes [ABCD].
      *>   E1: N(2) all spaces: D1 takes [ZZ].
      *>   G3: N(2) and a national PIC 99 holding spaces. GR1 c) has
      *>     no invalid-on-format exclusion, unlike b): D3 [WXYZ].
      *> A compiler with no default for a national group moves the
      *> content and DG and D3 hold spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DG PIC N(4) VALUE N"----".
       01 D1 PIC N(2) VALUE N"--".
       01 D3 PIC N(4) VALUE N"----".
       01 IN1.
          05 G1 GROUP-USAGE IS NATIONAL DEFAULT N"ABCD"
                DESTINATION DG.
             10 G1A PIC NN.
             10 G1B PIC NN.
       01 IN2.
          05 E1 PIC NN DEFAULT N"ZZ" DESTINATION D1.
       01 IN3.
          05 G3 GROUP-USAGE IS NATIONAL DEFAULT N"WXYZ"
                DESTINATION D3.
             10 G3A PIC NN.
             10 G3B PIC 99 USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO G1A G1B E1 G3A
           MOVE N"  " TO G3B (1:2)
           VALIDATE IN1
           VALIDATE IN2
           VALIDATE IN3
           DISPLAY "[" DG "]"
           DISPLAY "[" D1 "]"
           DISPLAY "[" D3 "]"
           STOP RUN.
