      *>--- conformance-case
      *> id: pb5577-default-contained-subscripted
      *> rules: [GR-13.18.17.4-1, GR-13.18.17.4-2, GR-13.18.18.4-6, GR-13.18.27.4-2, GR-8.4.6.2.1-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The container's GLOBAL R writes DEFAULT D(J), over its local
      *> table T and local subscript J, and DESTINATION G-OUT(K), over
      *> global items. An intermediate program declares its own D and J,
      *> and the innermost program, which validates R, its own T and D.
      *> Every word of the clauses is written in the outermost program,
      *> so each names that program's item (ISO §2023:8.4.6.2.1 GR3a): A
      *> holds a space, so its default is D(2) = 4 (§2023:13.18.17.4 GR1,
      *> GR2), moved to G-OUT(3) (§2023:13.18.18.4 GR6); the inner D and T
      *> keep 7 and 9 (kb/Work PB5577 review R2-1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577SO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R GLOBAL.
          05 A PIC 9 DEFAULT D(J) DESTINATION G-OUT(K).
       01 T.
          05 D PIC 9 OCCURS 3 VALUE 4.
       01 J PIC 9 VALUE 2.
       01 K PIC 9 VALUE 3 GLOBAL.
       01 G-T GLOBAL.
          05 G-OUT PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
           MOVE ZEROS TO G-T
           CALL "PB5577SM"
           DISPLAY "OUTER " G-T
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577SM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9 VALUE 8.
       01 J PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           CALL "PB5577SI"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577SI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9 VALUE 9.
       01 D PIC 9 VALUE 7.
       01  D-E PIC X.
       01  T-E PIC X.
       PROCEDURE DIVISION.
           MOVE SPACES TO R
           VALIDATE R
           MOVE D TO D-E
           MOVE T TO T-E
           DISPLAY "INNER " D-E T-E
           GOBACK.
       END PROGRAM PB5577SI.
       END PROGRAM PB5577SM.
       END PROGRAM PB5577SO.
