      *>--- conformance-case
      *> id: scope_8_6_2-p8
      *> rules: [GR-8.6.3-p8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.6.2 (Scope and life cycle of data). An output test:
      *> the DISPLAY lines of its .out are what the scope and
      *> persistence rules require of this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(4) VALUE "MAIN".
       PROCEDURE DIVISION.
           CALL "SUBPX3"
           DISPLAY WS-X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(4) VALUE "INIT".
       PROCEDURE DIVISION.
           DISPLAY WS-X
           MOVE "SUBPX3" TO WS-X
           DISPLAY WS-X
           EXIT PROGRAM.
       END PROGRAM SUBPX3.
       END PROGRAM MAINPX3.
