      *>--- conformance-case
      *> id: pb5577-destination-contained-function
      *> rules: [GR-13.18.18.4-6, GR-13.18.27.4-2, GR-14.9.50.4-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The container's GLOBAL R writes DESTINATION clauses whose
      *> subscripts activate functions, and its contained program
      *> validates R (§2023:13.18.27.4 GR2). The sending data "is moved
      *> to the data item referenced by each identifier-1 in the order
      *> specified, according to the rules for the MOVE statement"
      *> (§2023:13.18.18.4 GR6): "Item identification for identifier-2
      *> is performed immediately before the data is moved"
      *> (§2023:14.9.25.4 GR1), in the contained program's VALIDATE
      *> statement. A's receiver is
      *> G-OUT (INTEGER (2)), B's G-OUT (PB5577IX (3)), whose result is
      *> its argument: A = 7 and B = 8 give G-T = 078.
      *> (The activation was refused, COBOL7363: kb/Work PB7235.)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB5577IX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  ARG           PIC 9.
       01  RES           PIC 9.
       PROCEDURE DIVISION USING ARG RETURNING RES.
           MOVE ARG TO RES
           GOBACK.
       END FUNCTION PB5577IX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577FO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB5577IX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R GLOBAL.
          05 A PIC 9 DESTINATION G-OUT (FUNCTION INTEGER (2)).
          05 B PIC 9 DESTINATION G-OUT (FUNCTION PB5577IX (3)).
       01 G-T GLOBAL.
          05 G-OUT PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
           MOVE ZEROS TO G-T
           CALL "PB5577FI"
           DISPLAY "OUTER " G-T
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577FI.
       PROCEDURE DIVISION.
           MOVE "78" TO R
           VALIDATE R
           GOBACK.
       END PROGRAM PB5577FI.
       END PROGRAM PB5577FO.
