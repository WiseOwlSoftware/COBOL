      *>--- conformance-case
      *> id: suite02_default_of_a_national_group
      *> rules: [GR-13.18.17.4-1, 2014-GR-13.18.17.3-1,
      *>    2002-GR-13.16.16.3-1, 2002-GR-13.16.17.3-1,
      *>    2014-GR-13.18.18.3-1, GR-13.18.18.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.17.4 GR1 (§2014:13.18.17.3 GR1,
      *> §2002:13.16.16.3 GR1): the default value takes the place
      *> of an item that contains all spaces, here a national group
      *> item of two items, when the DESTINATION clause moves it.
      *> The second group is not all spaces and keeps its value. A
      *> compiler that uses the default for elementary items only
      *> moves the spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02DNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D1 PIC N(4) VALUE N"----".
       01  D2 PIC N(4) VALUE N"----".
       01  G1 GROUP-USAGE IS NATIONAL DEFAULT N"ABCD"
              DESTINATION D1.
           05  G1A PIC NN.
           05  G1B PIC NN.
       01  G2 GROUP-USAGE IS NATIONAL DEFAULT N"ABCD"
              DESTINATION D2.
           05  G2A PIC NN.
           05  G2B PIC NN.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO G1 G2A
           MOVE N"XY" TO G2B
           VALIDATE G1
           VALIDATE G2
           IF D1 = N"ABCD"
               DISPLAY "DEFAULT"
           ELSE
               DISPLAY "NO DEFAULT"
           END-IF
           IF D2 = N"  XY"
               DISPLAY "OWN VALUE"
           ELSE
               DISPLAY "NOT ITS VALUE"
           END-IF
           STOP RUN.
