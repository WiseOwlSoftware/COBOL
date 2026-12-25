      *>--- conformance-case
      *> id: GR-8_5_1_3_2-3
      *> rules: [GR-8.5.1.3.2-3, GR-8.5.1.3.2-p5, GR-8.5.1.3.1-p2,
      *>    SR-8.5.1.3.2-p1, 2014-SR-8.5.1.2.1-p1,
      *>    2014-GR-8.5.1.2.1-p5, 2014-GR-8.5.1.2-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.3.2 GR3 (Levels). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEVELS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  WS-COUNT PIC 9(2) VALUE 7.
       01  WS-REC.
           05  WS-A PIC X(3) VALUE "ABC".
           05  WS-B PIC X(3) VALUE "DEF".
           05  WS-C PIC X(3) VALUE "GHI".
       66  WS-AB RENAMES WS-A THRU WS-B.
       66  WS-BC RENAMES WS-B THROUGH WS-C.
       01  WS-FLAG PIC X VALUE "Y".
           88  FLAG-ON VALUE "Y".
           88  FLAG-OFF VALUE "N".
       01  WS-COUNT-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY WS-COUNT-E
           DISPLAY WS-AB
           DISPLAY WS-BC
           IF FLAG-ON
               DISPLAY "ON"
           ELSE
               DISPLAY "OFF"
           END-IF
           SET FLAG-OFF TO TRUE
           DISPLAY WS-FLAG
           STOP RUN.
