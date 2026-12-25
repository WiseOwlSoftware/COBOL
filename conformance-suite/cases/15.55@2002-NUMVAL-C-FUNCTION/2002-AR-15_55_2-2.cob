      *>--- conformance-case
      *> id: 2002-AR-15_55_2-2
      *> rules: [2002-AR-15.55.2-2, 2014-AR-15.63.2-2, 2002-AR-15.55.2-5,
      *>    2014-AR-15.63.2-5, AR-15.68.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.55.2 AR2 (NUMVAL-C function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:15.68.3 AR2: "Any leading or trailing spaces in
      *> argument-2 are ignored." WS-ARG2 has two and five of them, and
      *> argument-1 has one on each side of EUR: a compiler that keeps
      *> the leading or the trailing ones finds no currency string.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVCT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ARG1    PIC X(20) VALUE " EUR 1234.50".
       01  WS-ARG2    PIC X(10) VALUE "  EUR  ".
       01  WS-ARG3    PIC X(20) VALUE "U S 12.75".
       01  WS-ARG4    PIC X(5)  VALUE "U S".
       01  WS-RES     PIC 9(4)V99.
       01  WS-EDT     PIC 9(4).99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-RES = FUNCTION NUMVAL-C(WS-ARG1, WS-ARG2)
           MOVE WS-RES TO WS-EDT
           DISPLAY WS-EDT
           COMPUTE WS-RES = FUNCTION NUMVAL-C(WS-ARG3, WS-ARG4)
           MOVE WS-RES TO WS-EDT
           DISPLAY WS-EDT
           STOP RUN.
