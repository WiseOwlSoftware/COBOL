      *>--- conformance-case
      *> id: GR-13_7_4-5
      *> rules: [GR-13.7.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.4 GR5 (Linkage section). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ITEM PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           CALL "SUBPG" USING WS-ITEM
           DISPLAY WS-ITEM
           STOP RUN.
       END PROGRAM MAINPG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-ITEM PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION USING LK-ITEM.
           DISPLAY LK-ITEM
           INITIALIZE LK-ITEM ALL TO VALUE
           DISPLAY LK-ITEM
           GOBACK.
       END PROGRAM SUBPG.
