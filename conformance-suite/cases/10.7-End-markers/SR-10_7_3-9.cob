      *>--- conformance-case
      *> id: SR-10_7_3-9
      *> rules: [SR-10.7.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:10.7.3 SR9 (End markers). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Without AS the prototype's externalized name is DOUBLER-PROTO
      *> (§2023:12.3.8.4 GR11 NOTE 2), which GR11 a) and b) do not
      *> find; AS "DOUBLER" activates DOUBLER by GR11 a).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER-PROTO AS "DOUBLER" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
       END FUNCTION DOUBLER-PROTO.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER AS "DOUBLER".
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
           COMPUTE R = X * 2
           GOBACK.
       END FUNCTION DOUBLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLER-PROTO AS "DOUBLER".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 21.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION DOUBLER-PROTO (WS-N)
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
