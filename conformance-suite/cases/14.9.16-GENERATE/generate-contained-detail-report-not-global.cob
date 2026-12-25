      *>--- conformance-case
      *> id: generate-contained-detail-report-not-global
      *> rules: [2002-SR-14.8.15.2-3, 2014-SR-14.9.15.2-3,
      *>    SR-14.9.16.3-3, 2002-GR-13.12.3-1, 2014-GR-13.14.3-1,
      *>    GR-13.14.4-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the report
      *>    description entry and the reference both stand in the source
      *>    text"}
      *> control: generate-contained-detail-report-not-global-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.16.3 (§2014:14.9.15.2, §2002:14.8.15.2) SR3: where
      *> data-name-1 is defined in a containing program, the report
      *> description entry and the file description entry shall contain
      *> a GLOBAL clause. The report description has none. The control
      *> writes it. Fails if the marked line is accepted in silence.
      *> It fails too if the report groups of a report without the
      *> GLOBAL clause are global (§2023:13.14.4 GR1, §2014:13.14.3 GR1,
      *> §2002:13.12.3 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENCRD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "GENCRD.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT IS GLOBAL REPORT IS R-1.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R-1
           CALL "GENCRDIN"
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENCRDIN.
       PROCEDURE DIVISION.
       INNER-P.
<<         GENERATE DET-1.
       END PROGRAM GENCRDIN.
       END PROGRAM GENCRD.
