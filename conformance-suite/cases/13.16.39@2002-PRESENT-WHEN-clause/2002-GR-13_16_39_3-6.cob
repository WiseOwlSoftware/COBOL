      *>--- conformance-case
      *> id: 2002-GR-13_16_39_3-6
      *> rules: [2002-GR-13.16.39.3-6, GR-13.18.41.4-6]
      *> accept: [2002, 2023]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.39.3 GR6 (PRESENT WHEN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PWHEN6.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-OUT1 PIC X(3) VALUE "ZZZ".
000600 01 WS-OUT2 PIC X(3) VALUE "ZZZ".
000700 01 IN-REC.
000800    05 FLD1 PIC X(3) VALUE "ABC"
000900       DESTINATION WS-OUT1.
001000    05 FLD2 PIC X(3) VALUE "DEF"
001100       PRESENT WHEN WS-OUT1 = "ZZZ" OR WS-OUT1 = "ABC"
001200       DESTINATION WS-OUT2.
001300 PROCEDURE DIVISION.
001400 MAIN-PARA.
001500     VALIDATE IN-REC
001600     DISPLAY "OUT1=" WS-OUT1
001700     DISPLAY "OUT2=" WS-OUT2
001800     STOP RUN.
