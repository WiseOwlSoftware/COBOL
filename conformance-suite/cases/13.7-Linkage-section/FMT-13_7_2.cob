      *>--- conformance-case
      *> id: FMT-13_7_2
      *> rules: [FMT-13.7.2, 2014-FMT-13.7.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.2 (Linkage section). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-A PIC X(3) VALUE "ABC".
          05 WS-B PIC 9(2) VALUE 42.
       77 WS-N PIC 9(3) VALUE 7.
       01  WS-B-E PIC Z9.
       PROCEDURE DIVISION.
           CALL "SUBP" USING WS-REC WS-N
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LK-N-E PIC ZZ9.
       LINKAGE SECTION.
       01 LK-MAX CONSTANT AS 5.
       01 LK-T TYPEDEF PIC 9(2).
       77 LK-N PIC 9(3).
       01 LK-REC.
          05 LK-A PIC X(3).
          05 LK-B TYPE LK-T.
       PROCEDURE DIVISION USING LK-REC LK-N.
           DISPLAY LK-A
           MOVE LK-N TO LK-N-E
           DISPLAY LK-N-E
           DISPLAY LK-MAX
           ADD LK-MAX TO LK-B
           GOBACK.
       END PROGRAM SUBP.
