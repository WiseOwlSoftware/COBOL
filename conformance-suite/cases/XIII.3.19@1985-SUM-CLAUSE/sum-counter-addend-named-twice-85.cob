      *>--- conformance-case
      *> id: sum-counter-addend-named-twice-85
      *> rules: [1985-GR-XIII.3.19.4-10]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.19.4 GR10: "If two or more of the identifiers
      *> specify the same addend, then the addend is added into the
      *> sum counter as many times as the addend is referenced in
      *> the SUM clause." Here the addend is a sum counter: X names
      *> T of its own control footing twice (crossfooting, GR9 a.),
      *> and G names T of the lower footing twice (rolling forward,
      *> GR9 b.). The details are 5 with the key 1 and 7 with the
      *> key 2. The footing of key 1 shows T 5 and X 5 + 5 = 10,
      *> that of key 2 T 7 and X 7 + 7 = 14, and the final one G 10
      *> + 14 = 24. Both additions stand before the USE procedure
      *> (§1985:XIII.3.20.4 GR10 a. to c.). A compiler that adds a
      *> counter once for each SUM clause shows X 5 and 7, or G 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133SUM2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M133SUM2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  KA    PIC 9  VALUE 1.
       01  WS-A  PIC 9  VALUE 0.
       01  T-E   PIC Z9.
       01  X-E   PIC Z9.
       REPORT SECTION.
       RD  R-1 CONTROLS ARE FINAL KA.
       01  DE-1 TYPE DE LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE WS-A.
       01  CF-K TYPE CF KA LINE PLUS 1.
           05  T COLUMN 1 PIC 99 SUM WS-A.
           05  X COLUMN 5 PIC 99 SUM T T.
       01  CF-F TYPE CF FINAL LINE PLUS 1.
           05  G COLUMN 1 PIC 99 SUM T T.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CFK-SEC SECTION.
           USE BEFORE REPORTING CF-K.
       CFK-PARA.
           MOVE T TO T-E.
           MOVE X TO X-E.
           DISPLAY "T " T-E " X " X-E.
       CFF-SEC SECTION.
           USE BEFORE REPORTING CF-F.
       CFF-PARA.
           MOVE G TO T-E.
           DISPLAY "G " T-E.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           MOVE 5 TO WS-A.
           GENERATE DE-1.
           MOVE 2 TO KA.
           MOVE 7 TO WS-A.
           GENERATE DE-1.
           TERMINATE R-1.
           CLOSE PRT.
           STOP RUN.
