      *>--- conformance-case
      *> id: GR-8_5_1_3_2-2
      *> rules: [GR-8.5.1.3.2-2, 2014-FMT-13.6.1, 2014-FMT-13.7.1,
      *>    2014-GR-13.18.33.3-2, 2014-SR-13.18.33.2-5,
      *>    GR-13.18.33.4-2, 2002-GR-13.16.31.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.3.2 GR2 (Levels). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  WS-A PIC 9(3) VALUE 123.
       77  WS-B PIC X(5) VALUE "HELLO".
       01  WS-A-E PIC ZZ9.
       01  LS-C-E PIC Z9.
       LOCAL-STORAGE SECTION.
       77  LS-C PIC 9(2) VALUE 42.
       PROCEDURE DIVISION.
           MOVE WS-A TO WS-A-E
           DISPLAY WS-A-E
           DISPLAY WS-B
           MOVE LS-C TO LS-C-E
           DISPLAY LS-C-E
           CALL "SUB77" USING WS-A
           MOVE WS-A TO WS-A-E
           DISPLAY WS-A-E
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB77.
       DATA DIVISION.
       LINKAGE SECTION.
       77  LK-N PIC 9(3).
       PROCEDURE DIVISION USING LK-N.
           ADD 1 TO LK-N
           GOBACK.
       END PROGRAM SUB77.
       END PROGRAM MAIN77.
