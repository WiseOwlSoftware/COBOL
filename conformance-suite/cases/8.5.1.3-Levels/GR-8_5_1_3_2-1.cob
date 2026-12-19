      *>--- conformance-case
      *> id: GR-8_5_1_3_2-1
      *> rules: [GR-8.5.1.3.2-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.3.2 GR1 (Levels). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  FA PIC X(3) VALUE "ABC".
           05  FB PIC X(3) VALUE "DEF".
           05  FC PIC X(3) VALUE "GHI".
       66  AB RENAMES FA THRU FB.
       66  CC RENAMES FC.
       PROCEDURE DIVISION.
           DISPLAY AB
           DISPLAY CC
           MOVE "XYZ" TO CC
           MOVE "12" TO AB
           DISPLAY "[" REC "]"
           STOP RUN.
