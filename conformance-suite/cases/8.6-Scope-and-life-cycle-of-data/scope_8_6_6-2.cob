      *>--- conformance-case
      *> id: scope_8_6_6-2
      *> rules: [GR-8.6.1-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.6.6 (Scope and life cycle of data). An output test:
      *> the DISPLAY lines of its .out are what the scope and
      *> persistence rules require of this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-VAL PIC X(5) GLOBAL VALUE "HELLO".
       01 G-NUM PIC 9(3) GLOBAL VALUE 100.
       01  G-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "MIDDLEX3"
           DISPLAY G-VAL
           MOVE G-NUM TO G-NUM-E
           DISPLAY G-NUM-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDDLEX3.
       PROCEDURE DIVISION.
           DISPLAY G-VAL
           ADD 1 TO G-NUM
           CALL "INNERX3"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE G-NUM TO G-NUM-E
           DISPLAY G-NUM-E
           MOVE "WORLD" TO G-VAL
           ADD 10 TO G-NUM
           EXIT PROGRAM.
       END PROGRAM INNERX3.
       END PROGRAM MIDDLEX3.
       END PROGRAM OUTERX3.
