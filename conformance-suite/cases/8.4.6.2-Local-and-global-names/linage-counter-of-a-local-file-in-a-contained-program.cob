      *>--- conformance-case
      *> id: linage-counter-of-a-local-file-in-a-contained-program
      *> rules: [GR-8.4.6.2.6-p1, 2014-GR-8.4.5.1.5-p1,
      *>    2002-GR-8.4.5.1.5-p1, 2002-GR-13.3.4.3-3,
      *>    2014-GR-13.4.4.3-3, GR-13.4.5.4-3]
      *> flag: {kind: syntax, at: {from: 2002}, why: "A local name
      *>    of the containing program is no name of the contained one,
      *>    which the source text shows"}
      *> control:
      *>    linage-counter-of-a-local-file-in-a-contained-program-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.6 (§2014:8.4.5.1.5, §2002:8.4.5.1.5):
      *> "LINAGE-COUNTER is global if the GLOBAL clause is specified in
      *> the file description entry for the associated file; otherwise,
      *> it is local." The file description entry has no GLOBAL clause,
      *> and the contained program has no file.
      *> A compiler that lets every contained program see the counter
      *> fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCLOCN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "LCLOCN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F LINAGE IS 10 LINES.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           CALL "LCINN".
           CLOSE F.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCINN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE LINAGE-COUNTER TO N.
           DISPLAY "COUNTER " N.
           EXIT PROGRAM.
       END PROGRAM LCINN.
       END PROGRAM LCLOCN.
