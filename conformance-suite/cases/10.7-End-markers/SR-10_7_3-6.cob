      *>--- conformance-case
      *> id: SR-10_7_3-6
      *> rules: [SR-10.7.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:10.7.3 SR6 (End markers). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           DISPLAY "INTERFACE END MARKER OK".
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. SHAPEIF.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. AREA-OF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RESULT-VAL PIC 9(4).
       PROCEDURE DIVISION RETURNING RESULT-VAL.
       END METHOD AREA-OF.
       END INTERFACE SHAPEIF.
