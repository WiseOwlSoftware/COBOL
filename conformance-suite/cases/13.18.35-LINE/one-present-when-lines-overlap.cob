      *>--- conformance-case
      *> id: one-present-when-lines-overlap
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: one-present-when-lines-overlap-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR6 (§2014:13.18.35.2 SR6, §2002:13.16.33.2
      *> SR6): b) "If any two or more lines, or groups of lines,
      *> overlap each other, they shall each be subject to a different
      *> PRESENT WHEN clause." The two lines of GB are four lines apart
      *> and its repetitions two, so the second line of the first
      *> repetition is the first line of the third. Only the second is
      *> subject to such a clause, and the marked line lacks one.
      *> No line is absolute, so a), d) and e) do not refuse the group.
      *> Fails if a PRESENT WHEN clause on one of the two is enough.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWONEB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pwoneb.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  K PIC 9 VALUE 0.
       01  L-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 17.
       01  GB TYPE DETAIL.
           02  OCCURS 3 TIMES STEP 2.
<<             03  LINE PLUS 1.
                   05  COLUMN 1 PIC X VALUE "A".
               03  LINE PLUS 4 PRESENT WHEN K = 2.
                   05  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           PERFORM 2 TIMES
               ADD 1 TO K
               GENERATE GB
               MOVE LINE-COUNTER TO L-E
               DISPLAY "GB " L-E
           END-PERFORM.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
