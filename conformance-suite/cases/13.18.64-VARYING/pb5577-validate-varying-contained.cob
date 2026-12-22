      *>--- conformance-case
      *> id: pb5577-validate-varying-contained
      *> rules: [GR-13.18.64.4-3, GR-13.18.18.4-5, GR-13.18.64.1-p2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.64 VARYING clause of a GLOBAL record validated
      *> by a contained program. The clause names STEP-W, a local item
      *> of the containing program; no syntax rule asks a global name
      *> there (§2023:13.18.64.3), so the expression reads the
      *> container's STEP-W, 3, not the contained program's own
      *> STEP-W, 1: the name is resolved in the program that writes
      *> the entry. K is 3, 6, 9 (GR3), and the DESTINATION clause
      *> moves AMT to OUT-T(K): OUT-G is 0 0 1 0 0 2 0 0 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PV5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  STEP-W        PIC 9 VALUE 3.
       01  REC IS GLOBAL.
           05  ROW       OCCURS 3 VARYING K FROM STEP-W BY STEP-W.
               10  AMT   PIC 9 DESTINATION OUT-T(K).
       01  OUT-G IS GLOBAL.
           05  OUT-T     PIC 9 OCCURS 9.
       PROCEDURE DIVISION.
           MOVE ALL "0" TO OUT-G
           MOVE "123" TO REC
           CALL "INNER"
           DISPLAY OUT-G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  STEP-W        PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           VALIDATE REC
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM PV5.
