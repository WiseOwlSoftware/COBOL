      *>--- conformance-case
      *> id: 2002-SR-13_6_2-3
      *> rules: [2002-SR-13.6.2-3, 2014-SR-13.7.2-3, 2002-SR-13.6.2-5,
      *>    2014-SR-13.7.2-5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.6.2 SR3 (Linkage section). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(4) VALUE 12.
       01 WS-TXT PIC X(5) VALUE "ABCDE".
       01  WS-NUM-E PIC ZZZ9.
       PROCEDURE DIVISION.
           CALL "SUBP" USING BY REFERENCE WS-NUM
                             BY CONTENT WS-TXT
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           DISPLAY WS-TXT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NUM PIC 9(4).
       01 LK-TXT PIC X(5).
       PROCEDURE DIVISION USING LK-NUM LK-TXT.
           ADD 30 TO LK-NUM
           MOVE "VWXYZ" TO LK-TXT
           DISPLAY LK-TXT
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
