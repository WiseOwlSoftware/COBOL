      *>--- conformance-case
      *> id: scope_8_6_2-p1
      *> rules: [GR-8.6.3-p2, GR-8.6.3-p1]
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
       01 EXT-REC EXTERNAL.
          05 EXT-VAL PIC X(5).
       01 INT-REC PIC X(5) VALUE "LOCAL".
       PROCEDURE DIVISION.
           MOVE "SHARE" TO EXT-VAL
           CALL "SUBPX3"
           DISPLAY EXT-VAL
           DISPLAY INT-REC
           STOP RUN.
       END PROGRAM MAINPX3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-REC EXTERNAL.
          05 EXT-VAL PIC X(5).
       01 INT-REC PIC X(5) VALUE "OTHER".
       PROCEDURE DIVISION.
           DISPLAY EXT-VAL
           DISPLAY INT-REC
           MOVE "AGAIN" TO EXT-VAL
           MOVE "XXXXX" TO INT-REC
           EXIT PROGRAM.
       END PROGRAM SUBPX3.
