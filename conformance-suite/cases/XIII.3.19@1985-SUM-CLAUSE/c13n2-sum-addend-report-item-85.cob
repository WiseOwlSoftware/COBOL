      *>--- conformance-case
      *> id: c13n2-sum-addend-report-item-85
      *> rules: [1985-SR-XIII.3.19.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13n2-sum-addend-report-item-85-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.19.3 SR1: "Identifier-1 must reference a numeric data
      *> item. If identifier-1 is defined in the Report Section,
      *> identifier-1 must reference a sum counter. If the UPON phrase is
      *> omitted, any identifiers in the associated SUM clause which are
      *> themselves sum counters must be defined either in the same report
      *> group that contains this SUM clause or in a report group which is
      *> at a lower level in the control hierarchy of this report. If the
      *> UPON phrase is specified, any identifiers in the associated SUM
      *> clause must not be sum counters."
      *> This leg: the addend is defined in the report section and is no
      *> sum counter. The later texts allow it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C28A79F634.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13n2s.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 99 VALUE 7.
       01 WS-K PIC 9 VALUE 1.
       REPORT SECTION.
       RD R-1 CONTROL IS FINAL PAGE LIMIT 20.
       01 DET-A TYPE DE LINE PLUS 1.
          02 D-A COLUMN 1 PIC 99 SOURCE WS-A.
       01 TYPE CF FINAL LINE PLUS 1.
<<        02 COLUMN 1 PIC 999 SUM D-A.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
