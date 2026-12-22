      *>--- conformance-case
      *> id: GR-13_7_4-4
      *> rules: [GR-13.7.4-4, 2014-GR-13.7.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.7.4 GR4 (Linkage section). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ADDTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-E PIC ZZ9.
       01  B-E PIC ZZ9.
       LINKAGE SECTION.
       01 A PIC 9(3).
       01 B PIC 9(3).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING A B RETURNING R.
           MOVE A TO A-E
           MOVE B TO B-E
           DISPLAY A-E B-E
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
       01  Z-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION ADDTWO(X Y) TO Z
           MOVE Z TO Z-E
           DISPLAY Z-E
           STOP RUN.
       END PROGRAM MAINP.
