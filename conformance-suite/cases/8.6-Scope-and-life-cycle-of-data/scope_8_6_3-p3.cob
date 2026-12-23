      *>--- conformance-case
      *> id: scope_8_6_3-p3
      *> rules: [GR-8.6.4-p6, GR-8.6.4-p3, GR-8.6.4-p7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.6.3 (Scope and life cycle of data). An output test:
      *> the DISPLAY lines of its .out are what the scope and
      *> persistence rules require of this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROGX3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBPROGX3"
           CALL "SUBPROGX3"
           CALL "SUBPROGX3"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROGX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       SUB-PARA.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "COUNT=" CNT-E
           EXIT PROGRAM.
       END PROGRAM SUBPROGX3.
       END PROGRAM MAINPROGX3.
