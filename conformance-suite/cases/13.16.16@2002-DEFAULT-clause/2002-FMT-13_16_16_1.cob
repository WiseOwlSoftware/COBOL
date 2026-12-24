      *>--- conformance-case
      *> id: 2002-FMT-13_16_16_1
      *> rules: [2002-FMT-13.16.16.1, 2014-FMT-13.18.17.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.16.1 (DEFAULT clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SRC     PIC 9(3) VALUE 42.
       01  WS-A       PIC 9(3) VALUE 5 DEFAULT IS 7.
       01  WS-B       PIC X(4) VALUE "ABCD" DEFAULT IS NONE.
       01  WS-C       PIC 9(3) VALUE 9 DEFAULT IS WS-SRC.
       01  WS-A-E PIC ZZ9.
       01  WS-C-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-A TO WS-A-E
           DISPLAY WS-A-E
           DISPLAY WS-B
           MOVE WS-C TO WS-C-E
           DISPLAY WS-C-E
           MOVE 123 TO WS-A
           MOVE WS-A TO WS-A-E
           DISPLAY WS-A-E
           STOP RUN.
