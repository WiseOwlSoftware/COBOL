      *>--- conformance-case
      *> id: scope_8_6_5-p6
      *> rules: [GR-8.6.6-p6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.6.5 (Scope and life cycle of data). An output test:
      *> the DISPLAY lines of its .out are what the scope and
      *> persistence rules require of this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROGX3.
       PROCEDURE DIVISION.
           CALL "SUBPROGX3"
           CALL "SUBPROGX3"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROGX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       01  WS-COUNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO WS-COUNT
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY WS-COUNT-E
           GOBACK.
       END PROGRAM SUBPROGX3.
       END PROGRAM MAINPROGX3.
