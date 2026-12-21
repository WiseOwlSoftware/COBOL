      *>--- conformance-case
      *> id: GR-8_4_3_1_4-1
      *> rules: [GR-8.4.3.1.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.1.4 GR1 (Identifier). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 ITM PIC X(6) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
           MOVE "ABCDEF" TO ITM(1)
           MOVE "GHIJKL" TO ITM(2)
           MOVE "MNOPQR" TO ITM(3)
           DISPLAY ITM OF GRP(2)(3:2)
           DISPLAY FUNCTION REVERSE("abcdef")(2:3)
           STOP RUN.
