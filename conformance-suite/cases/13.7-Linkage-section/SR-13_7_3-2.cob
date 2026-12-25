      *>--- conformance-case
      *> id: SR-13_7_3-2
      *> rules: [SR-13.7.3-2, 2014-SR-13.7.2-4, 2014-SR-13.7.2-2,
      *>    SR-13.7.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.7.3 SR2 (Linkage section). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ADD-TEN IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN  PIC 9(4).
       01 RES-OUT PIC 9(4).
       PROCEDURE DIVISION USING ARG-IN RETURNING RES-OUT.
       END FUNCTION ADD-TEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ADD-TEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(4) VALUE 32.
       01 WS-RES PIC 9(4).
       01  WS-RES-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE ADD-TEN(WS-NUM) TO WS-RES
           MOVE WS-RES TO WS-RES-E
           DISPLAY WS-RES-E
           MOVE 5 TO WS-NUM
           MOVE ADD-TEN(WS-NUM) TO WS-RES
           MOVE WS-RES TO WS-RES-E
           DISPLAY WS-RES-E
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ADD-TEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN  PIC 9(4).
       01 RES-OUT PIC 9(4).
       PROCEDURE DIVISION USING ARG-IN RETURNING RES-OUT.
           COMPUTE RES-OUT = ARG-IN + 10
           GOBACK.
       END FUNCTION ADD-TEN.
