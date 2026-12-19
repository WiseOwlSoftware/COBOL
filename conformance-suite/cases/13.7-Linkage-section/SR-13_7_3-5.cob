      *>--- conformance-case
      *> id: SR-13_7_3-5
      *> rules: [SR-13.7.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR5 (Linkage section). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P-IN  PIC 9(4).
       01 P-OUT PIC 9(4).
       PROCEDURE DIVISION USING P-IN RETURNING P-OUT.
           COMPUTE P-OUT = P-IN * 2
           GOBACK.
       END FUNCTION TWICE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TWICE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 21.
       01 R PIC 9(4).
       01  R-E PIC ZZZ9.
       01  A-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION TWICE(A) TO R
           MOVE R TO R-E
           DISPLAY R-E
           MOVE A TO A-E
           DISPLAY A-E
           STOP RUN.
       END PROGRAM MAINP.
