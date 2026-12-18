      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_19
      *> rules: [2002-GR-C.2.1-T1.19]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 19 (?). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GEOTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X-ႠႡ        PIC 9(3) VALUE 5.
       01  Y-აბგ       PIC X(5) VALUE "HELLO".
       01  ჰჱჲ-Z       PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 10 TO X-ႠႡ.
           DISPLAY X-ႠႡ.
           DISPLAY Y-აბგ.
           COMPUTE ჰჱჲ-Z = X-ႠႡ * 2.
           DISPLAY ჰჱჲ-Z.
           STOP RUN.
