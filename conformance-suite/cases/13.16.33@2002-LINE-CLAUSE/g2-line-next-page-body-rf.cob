      *>--- conformance-case
      *> id: g2-line-next-page-body-rf
      *> rules: [2002-SR-13.16.33.2-8, 2002-GR-13.16.33.3-4,
      *>    2014-SR-13.18.35.2-8, SR-13.18.35.3-8,
      *>    2014-GR-13.18.35.3-4, GR-13.18.35.4-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.33.2 SR8 - "The NEXT PAGE phrase may appear only
      *> in the description of a body group or a report footing".
      *> The granted forms are written on a control heading (CH-F)
      *> and a detail (DE-N), both body groups (§2002:13.16.55.2
      *> SR15), and on the report footing (RF-N); the program must be
      *> ACCEPTED and each phrase acts as 13.16.33.3 says.
      *> R-L: PAGE LIMIT 8, HEADING 1, FIRST DETAIL 2, LAST DETAIL 6,
      *> FOOTING 7; no page heading or footing. INITIATE: PC 1.
      *>  GENERATE 1: CH FINAL is printed first (14.8.15.3 GR4 c));
      *>    it is the chronologically first body group, so no page
      *>    fit test (13.16.33.3 GR4): page 1 line 2 "H1".
      *>    DE-N: its first LINE has NEXT PAGE -> fit unsuccessful
      *>    (GR4 a)) -> page advance (14.8.15.3 GR6): PC 2, LC 0;
      *>    page 2 line 4 "D1".
      *>  GENERATE 2: DE-N again -> advance: PC 3; page 3 line 4 "D2".
      *>  TERMINATE: no control footing; the report footing has an
      *>    absolute LINE with NEXT PAGE -> "the first line is
      *>    printed beginning on a new page" (GR5 a)): page 4 line 3
      *>    "R1".
      *> The report file is not read back (its record structure is the
      *> implementor's, §2002:13.3.4.3 GR4): after each GENERATE and the
      *> TERMINATE the program shows PAGE-COUNTER and LINE-COUNTER, the
      *> line counter naming the last line printed (§2002:8.4.2.14.3):
      *>   G1 P2 L4, G2 P3 L4, T P4 L3.
      *> Fails if any NEXT PAGE is refused, ignored, or advances on the
      *> first group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LIN01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2lin01.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-L.
       WORKING-STORAGE SECTION.
       01  WS-PC   PIC Z.
       01  WS-LC   PIC Z.
       01  WS-N    PIC 9     VALUE 0.
       REPORT SECTION.
       RD  R-L CONTROL IS FINAL
               PAGE LIMIT 8 LINES HEADING 1 FIRST DETAIL 2
               LAST DETAIL 6 FOOTING 7.
       01  CH-F TYPE CH FINAL.
           02  LINE 2 ON NEXT PAGE.
               03  COLUMN 1 PIC X VALUE "H".
               03  COLUMN 2 PIC X VALUE "1".
       01  DE-N TYPE DE.
           02  LINE 4 ON NEXT PAGE.
               03  COLUMN 1 PIC X VALUE "D".
               03  COLUMN 2 PIC 9 SOURCE WS-N.
       01  RF-N TYPE RF.
           02  LINE 3 ON NEXT PAGE.
               03  COLUMN 1 PIC X VALUE "R".
               03  COLUMN 2 PIC X VALUE "1".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R-L
           MOVE 1 TO WS-N
           GENERATE DE-N
           MOVE PAGE-COUNTER TO WS-PC
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "G1 P" WS-PC " L" WS-LC
           MOVE 2 TO WS-N
           GENERATE DE-N
           MOVE PAGE-COUNTER TO WS-PC
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "G2 P" WS-PC " L" WS-LC
           TERMINATE R-L
           MOVE PAGE-COUNTER TO WS-PC
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "T P" WS-PC " L" WS-LC
           CLOSE PRT
           STOP RUN.
