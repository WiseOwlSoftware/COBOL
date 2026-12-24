      *>--- conformance-case
      *> id: 2002-GR-13_16_14_3-11
      *> rules: [GR-13.18.14.4-11, 2002-GR-13.16.14.3-11]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.14.3 GR11: "If an entry containing a LINE clause
      *> has no subordinate entry defining a printable item, the
      *> resultant report line will be blank." The second of three LINE
      *> clauses has no printable item under it. The lines are 2, 3 and
      *> 4, and LINE-COUNTER is 4 after the group.
      *> A compiler that prints no line for the entry displays 3. That
      *> the line is blank is seen only on the storage medium.
      *> No RECORD clause: the logical record structure of a report is
      *> the implementor's (§2002:13.3.4.3 GR4), so an explicit size
      *> may not hold it; a report file needs no RECORD clause
      *> (§2002:13.16.41.2 SR1).
      *> §2023:13.18.14.4 GR11. Fails if the entry prints no line: LC
      *> would be 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWBLANK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWBLANK.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC Z(4)9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES.
       01  DET TYPE DETAIL.
           05 LINE 2.
              10 COLUMN 1 PIC X(3) VALUE "AAA".
           05 LINE PLUS 1.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "LC=" WS-LC
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
