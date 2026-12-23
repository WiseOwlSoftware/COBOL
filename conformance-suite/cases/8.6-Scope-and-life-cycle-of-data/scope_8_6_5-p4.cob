      *>--- conformance-case
      *> id: scope_8_6_5-p4
      *> rules: [GR-8.6.6-p4, GR-8.6.4-p4, GR-8.6.4-p7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.6.5 (Scope and life cycle of data). An output test:
      *> the DISPLAY lines of its .out are what the scope and
      *> persistence rules require of this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECURX3 RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01  L-E PIC X.
       LOCAL-STORAGE SECTION.
       01 L PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO N
           MOVE N TO L
           IF N < 3
               CALL "RECURX3"
           END-IF
           MOVE L TO L-E
           DISPLAY L-E
           GOBACK.
