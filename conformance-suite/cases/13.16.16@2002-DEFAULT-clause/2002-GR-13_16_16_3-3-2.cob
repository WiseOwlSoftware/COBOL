      *>--- conformance-case
      *> id: 2002-GR-13_16_16_3-3-2
      *> rules: [2002-GR-13.16.16.3-3, 2014-GR-13.18.17.3-3,
      *>    2014-GR-13.18.17.3-1, 2002-GR-14.8.46.3-6,
      *>    2002-GR-13.16.16.3-1]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.16.3 GR3 (DEFAULT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFGR3.
      *> §2002:13.16.16.3 GR3: with no DEFAULT clause the default value
      *> is the implicit INITIALIZE value (zero for a numeric item);
      *> §2002:13.16.17.3 GR3 moves that default to the destination.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IN-REC.
           05  IN-N   PIC 9(3) DESTINATION WS-N.
           05  IN-X   PIC X(3) DESTINATION WS-X.
       01  WS-N       PIC 9(3) VALUE 555.
       01  WS-X       PIC X(3) VALUE "---".
       01  WS-E       PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC   " TO IN-REC
           VALIDATE IN-REC
           MOVE WS-N TO WS-E
           DISPLAY "[" WS-E "]"
           DISPLAY "[" WS-X "]"
           IF IN-REC(1:3) = "ABC"
               DISPLAY "UNCHANGED"
           ELSE
               DISPLAY "CHANGED"
           END-IF
           STOP RUN.
