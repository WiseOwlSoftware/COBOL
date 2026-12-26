      *>--- conformance-case
      *> id: sort-file-described-in-both-programs-85
      *> rules: [1985-SR-XI.2.3.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of sort-file-described-in-the-container-only-85: the
      *> contained program describes the sort file it selects.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21SCO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "M21SC.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC.
           05  SRT-K PIC X(2).
       PROCEDURE DIVISION.
       OUTER-P.
           CALL "M21SCI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21SCI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "M21SC.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC.
           05  SRT-K PIC X(2).
       PROCEDURE DIVISION.
       INNER-P.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM M21SCI.
       END PROGRAM M21SCO.
