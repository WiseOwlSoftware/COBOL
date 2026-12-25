      *>--- conformance-case
      *> id: pb8180_group_value_sections
      *> rules: [GR-13.18.63.4-5, GR-13.18.63.4-4,
      *>    2002-GR-13.16.61.3-5, 2014-GR-13.18.63.3-5,
      *>    2002-FMT-13.16.61.1, 2014-FMT-13.18.63.1, FMT-13.18.63.2,
      *>    2014-GR-13.18.63.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8180. The VALUE of a group over numeric items in
      *> the sections and usages of the later editions. §2023:13.18.63.4
      *> GR5: "the group area is initialized without consideration for
      *> the individual elementary or group items contained within
      *> this group".
      *> DERIVATION:
      *>   NL in local storage is A4 at each activation, also after
      *>   the first moved 11 to it; its characters are read by
      *>   reference modification, and the group is named nowhere.
      *>   NN is national: its two occurrences are N"A4" and N"X7".
      *>   NA is addressed (ADDRESS OF its group) and is A4 too.
      *>   ND takes a table VALUE by occurrence: 12, then C5.
      *>   NV: INITIALIZE GV ALL TO VALUE has no receiving operand
      *>   (§2023:14.9.20.4 GR5 c 1 b asks for a VALUE clause "in the
      *>   data description entry of the elementary data item"), so
      *>   the item keeps D4; THEN TO DEFAULT moves zero to it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8180S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 GN GROUP-USAGE NATIONAL VALUE N"A4X7".
          05 NN PIC 9(2) OCCURS 2 TIMES.
       01 GA VALUE "A4".
          05 NA PIC 9(2).
       01 GD.
          05 GE OCCURS 2 TIMES VALUES "12" "C5" FROM (1).
             10 ND PIC 9(2).
       01 GV VALUE "D4".
          05 NV PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB8180L"
           CALL "PB8180L"
           IF NN (1) IS NUMERIC DISPLAY "NN 1 NUMERIC"
             ELSE DISPLAY "NN 1 NOT NUMERIC" END-IF
           IF NN (2) IS NUMERIC DISPLAY "NN 2 NUMERIC"
             ELSE DISPLAY "NN 2 NOT NUMERIC" END-IF
           SET P TO ADDRESS OF GA
           DISPLAY "NA " NA (1:2)
           DISPLAY "ND " ND (1) (1:2) " " ND (2) (1:2)
           INITIALIZE GV ALL TO VALUE
           DISPLAY "NV " NV (1:2)
           INITIALIZE GV ALL TO VALUE THEN TO DEFAULT
           DISPLAY "NV " NV (1:2)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8180L.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 GL VALUE "A4".
          05 NL PIC 9(2).
       PROCEDURE DIVISION.
       L-PARA.
           DISPLAY "NL " NL (1:2)
           MOVE 11 TO NL
           DISPLAY "NL " NL (1:2)
           GOBACK.
       END PROGRAM PB8180L.
       END PROGRAM PB8180S.
