      *>--- conformance-case
      *> id: 2002-GR-14_7-p2
      *> rules: [2002-GR-14.7-p2, 2014-GR-14.8-p2, 2014-GR-14.8-p1,
      *>    2002-GR-14.7-p1]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.7 p2 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TXT PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
           CALL "SUBP" USING BY REFERENCE WS-TXT
               ON EXCEPTION
                   DISPLAY "MISMATCH"
               NOT ON EXCEPTION
                   DISPLAY "CONFORM"
           END-CALL
           DISPLAY WS-TXT
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NUM PIC 9(4).
       PROCEDURE DIVISION USING LK-NUM.
           MOVE 9999 TO LK-NUM
           GOBACK.
       END PROGRAM SUBP.
