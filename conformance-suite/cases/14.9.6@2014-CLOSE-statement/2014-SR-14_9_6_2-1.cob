      *>--- conformance-case
      *> id: 2014-SR-14_9_6_2-1
      *> rules: [2002-SR-14.8.6.2-1, 2014-SR-14.9.6.2-1, SR-14.9.6.3-1,
      *>    2002-GR-9.1.9-p1, 2014-GR-9.1.9-p1, GR-9.1.9-p1]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "The file control entry shows the organization"}
      *> control: 2014-SR-14_9_6_2-1-ok
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §2023:14.9.6.3 (§2014:14.9.6.2, §2002:14.8.6.2) SR1: the NO
      *> REWIND, REEL and UNIT phrases may be used only with files of
      *> sequential organization. F is relative and the statement writes
      *> UNIT. The control makes the file sequential. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCUN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rcun.dat"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC.
          05 K PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
<<         CLOSE F UNIT
           DISPLAY "DONE"
           STOP RUN.
