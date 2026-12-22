      *>--- conformance-case
      *> id: FMT-13_18_40_2
      *> rules: [FMT-13.18.40.2, GR-13.18.40.1-p1, GR-8.3.4-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.2 (PICTURE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PICTURE IS 9(3) VALUE 42.
       01 WS-B PIC ZZ9.
       01 WS-C PIC IS X(5) VALUE "HELLO".
       01 WS-D PICTURE 9(4) VALUE 7.
       01  WS-A-E PIC ZZ9.
       01  WS-D-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE WS-A TO WS-B
           MOVE WS-A TO WS-A-E
           DISPLAY WS-A-E
           DISPLAY "[" WS-B "]"
           DISPLAY WS-C
           MOVE WS-D TO WS-D-E
           DISPLAY WS-D-E
           STOP RUN.
