      *>--- conformance-case
      *> id: scope_8_6_3-p4
      *> rules: [GR-8.6.3-p5, GR-8.6.4-p4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.6.3 (Scope and life cycle of data). An output test:
      *> the DISPLAY lines of its .out are what the scope and
      *> persistence rules require of this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPX3.
       PROCEDURE DIVISION.
           CALL "SUBPX3"
           CALL "SUBPX3"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0.
       01  LS-N-E PIC X.
       01  WS-N-E PIC X.
       LOCAL-STORAGE SECTION.
       01 LS-N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO WS-N
           ADD 1 TO LS-N
           MOVE LS-N TO LS-N-E
           MOVE WS-N TO WS-N-E
           DISPLAY "LS=" LS-N-E " WS=" WS-N-E
           GOBACK.
       END PROGRAM SUBPX3.
       END PROGRAM MAINPX3.
