      *>--- conformance-case
      *> id: report-file-without-a-report-description
      *> rules: [1985-SR-IV.6.3.2.1-p2, 1985-SR-XIII.3.3.3-1,
      *>    SR-13.18.46.3-1, 2014-SR-13.18.46.2-1,
      *>    2002-SR-13.16.44.2-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-report-name-without-rd-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:IV.6.3.2.1 p2: a file description entry with the REPORT
      *> clause has at least one report description entry. The program
      *> has no report section at all. The report-name R1 is then the
      *> subject of no entry either (§1985:XIII.3.3.3 SR1), which no
      *> program can avoid. A compiler that looks the report-names up
      *> only when there is a report section accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D53N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d53n.prt".
       DATA DIVISION.
       FILE SECTION.
<<     FD  PRT REPORT IS R1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
