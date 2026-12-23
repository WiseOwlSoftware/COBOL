      *>--- conformance-case
      *> id: pb8190-strong-type-depending-maximum
      *> rules: [GR-8.5.3.1-p6, 2002-GR-8.5.3-p6, 2014-GR-8.5.3-p6]
      *> source-format: fixed
      *>---
      *> kb/Work PB8190. Two occurs-depending tables with two maximums:
      *> the item at character 7 of the called program's REC-T has no
      *> corresponding item in the caller's, so the two are not
      *> equivalent (2002 and 2014 8.5.3, 2023 8.5.3.1). The conforming
      *> twin is pb8190_strong_type_occurs_depending.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8190G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DN PIC 9 GLOBAL VALUE 3.
       01  REC-T IS TYPEDEF STRONG.
           05  G OCCURS 1 TO 3 DEPENDING ON DN.
               10  F PIC X(2).
       01  R TYPE REC-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO F OF R (1).
           CALL "PB8190H" AS NESTED USING R.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8190H.
       DATA DIVISION.
       LINKAGE SECTION.
       01  REC-T IS TYPEDEF STRONG.
           05  G OCCURS 1 TO 4 DEPENDING ON DN.
               10  F PIC X(2).
       01  P TYPE REC-T.
       PROCEDURE DIVISION USING P.
       SUB-PARA.
           DISPLAY F OF P (1).
           GOBACK.
       END PROGRAM PB8190H.
       END PROGRAM PB8190G.
