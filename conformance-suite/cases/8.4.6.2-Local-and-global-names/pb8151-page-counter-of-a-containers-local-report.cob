      *>--- conformance-case
      *> id: pb8151-page-counter-of-a-containers-local-report
      *> rules: [1985-GR-X.4.4.4-1, GR-8.4.6.2.1-1,
      *>    2014-GR-8.4.5.1.4-p1, 2002-GR-13.12.3-1,
      *>    2014-GR-13.14.3-1, GR-13.14.4-1, 2002-GR-8.4.5.1.4-p1,
      *>    GR-8.4.6.2.5-p1]
      *> flag: {kind: syntax, at: {from: 85}, why: "the report
      *>    description entry and the reference both stand in the source
      *>    text"}
      *> control: l1c27_global_report_counters
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB8151. The only report whose description generates
      *> PAGE-COUNTER is described in the containing program without
      *> the GLOBAL clause, so the register is a local name of that
      *> program (§1985:X.4.4.4 GR1, §2002:8.4.5.1.4, §2014:8.4.5.1.4,
      *> §2023:8.4.6.2.5), and the contained program cannot reference
      *> it: §2023:8.4.6.2.1 GR1 takes only the global names of a
      *> containing source element. The file description entry is
      *> global, as in the control, whose report description entry has
      *> the GLOBAL clause too and whose contained program reads both
      *> registers. Fails if the register of every report is a global
      *> name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8151BM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P8151B.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F IS GLOBAL REPORT IS RP.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "A".
       REPORT SECTION.
       RD  RP PAGE LIMIT IS 20 LINES HEADING 1
           FIRST DETAIL 3 LAST DETAIL 15 FOOTING 18.
       01  DT TYPE IS DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           INITIATE RP.
           GENERATE DT.
           GENERATE DT.
           CALL "P8151BS".
           TERMINATE RP.
           CLOSE F.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8151BS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC Z9.
       PROCEDURE DIVISION.
       SUB-PARA.
<<         MOVE PAGE-COUNTER TO N.
           DISPLAY N.
           EXIT PROGRAM.
       END PROGRAM P8151BS.
       END PROGRAM P8151BM.
