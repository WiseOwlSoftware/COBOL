      *>--- conformance-case
      *> id: next_group_integers_at_their_limits
      *> rules: [2002-SR-13.16.35.2-1, 2014-SR-13.18.37.2-1,
      *>    SR-13.18.37.3-1, SR-13.18.37.3-7, 2014-SR-13.18.37.2-7,
      *>    2002-SR-13.16.35.2-7]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.3 SR1 (§2002:13.16.35.2 SR1, §2014:13.18.37.2
      *> SR1): "Integer-1 and integer-2 shall not exceed the page
      *> limit, or 9999 if the report is not divided into pages." The
      *> integers here are equal to their limits, so all are legal. R-P
      *> has 20 lines. The page footing on line 19 has NEXT GROUP 20,
      *> and LINE-COUNTER is 20 after it (§2023:13.18.37.4 GR5 a). The
      *> detail has NEXT GROUP PLUS 20: 4 + 20 is past the footing
      *> line, so LINE-COUNTER is set to FOOTING, 17, and the next
      *> detail begins a page (GR4 b). R-U has no pages: the second
      *> detail stands at 1 + 9999 + 1 = 10001.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXTLIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRP ASSIGN TO "nxtlimp.txt".
           SELECT PRU ASSIGN TO "nxtlimu.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRP REPORT IS R-P.
       FD  PRU REPORT IS R-U.
       WORKING-STORAGE SECTION.
       01  LC-E PIC ZZZZ9.
       01  PC-E PIC Z9.
       REPORT SECTION.
       RD  R-P PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  DE-P TYPE DE LINE PLUS 1 NEXT GROUP PLUS 20.
           02  COLUMN 1 PIC X VALUE "D".
       01  PF-P TYPE PF LINE 19 NEXT GROUP 20.
           02  COLUMN 1 PIC X VALUE "F".
       RD  R-U.
       01  DE-U TYPE DE LINE PLUS 1 NEXT GROUP PLUS 9999.
           02  COLUMN 1 PIC X VALUE "D".
       01  DL-U TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "L".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRP PRU
           INITIATE R-P R-U
           GENERATE DE-P
           GENERATE DE-P
           MOVE PAGE-COUNTER OF R-P TO PC-E
           DISPLAY "PAGED DETAILS, PAGE " PC-E
           TERMINATE R-P
           MOVE LINE-COUNTER OF R-P TO LC-E
           DISPLAY "PAGE FOOTING " LC-E
           GENERATE DE-U
           GENERATE DL-U
           MOVE LINE-COUNTER OF R-U TO LC-E
           DISPLAY "UNPAGED DETAIL " LC-E
           TERMINATE R-U
           CLOSE PRP PRU
           STOP RUN.
