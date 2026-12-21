      *>--- conformance-case
      *> id: GR-13_7_4-4
      *> rules: [GR-13.7.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.4 GR4 (Linkage section). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ADDTWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(3).
       01 B PIC 9(3).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING A B RETURNING R.
           DISPLAY A B
           COMPUTE R = A + B
           GOBACK.
       END FUNCTION ADDTWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ADDTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(3) VALUE 12.
       01 Y PIC 9(3) VALUE 30.
       01 Z PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION ADDTWO(X Y) TO Z
           DISPLAY Z
           STOP RUN.
       END PROGRAM MAINP.
