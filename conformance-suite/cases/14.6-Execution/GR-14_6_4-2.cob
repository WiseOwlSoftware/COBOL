      *>--- conformance-case
      *> id: GR-14_6_4-2
      *> rules: [GR-14.6.4-2, AR-15.3-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.6.4 GR2 (Execution). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNEVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A        PIC 9(3) VALUE 5.
       01  B        PIC 9(3) VALUE 12.
       01  R        PIC 9(3) VALUE 0.
       01  R-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MAX (A B)
           MOVE R TO R-E
           DISPLAY R-E
           MOVE 20 TO A
           COMPUTE R = FUNCTION MAX (A B)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION MOD (17 5)
           MOVE R TO R-E
           DISPLAY R-E
           DISPLAY FUNCTION UPPER-CASE ("abc")
           DISPLAY FUNCTION REVERSE ("XYZ")
           STOP RUN.
