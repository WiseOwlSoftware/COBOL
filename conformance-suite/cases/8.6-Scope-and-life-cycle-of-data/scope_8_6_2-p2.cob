      *>--- conformance-case
      *> id: scope_8_6_2-p2
      *> rules: [GR-8.6.3-p2]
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
       01 SHARED-REC EXTERNAL.
          05 SH-A PIC X(5).
          05 SH-B PIC 9(3).
       01 LOCAL-REC PIC X(5) VALUE "MAIN ".
       01  SH-B-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE "AAAAA" TO SH-A
           MOVE 1 TO SH-B
           CALL "SUBPX3"
           DISPLAY SH-A
           MOVE SH-B TO SH-B-E
           DISPLAY SH-B-E
           DISPLAY LOCAL-REC
           STOP RUN.
       END PROGRAM MAINPX3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-REC EXTERNAL.
          05 SH-A PIC X(5).
          05 SH-B PIC 9(3).
       01 LOCAL-REC PIC X(5) VALUE "SUB  ".
       PROCEDURE DIVISION.
           ADD 41 TO SH-B
           MOVE "BBBBB" TO SH-A
           MOVE "XXXXX" TO LOCAL-REC
           GOBACK.
       END PROGRAM SUBPX3.
