      *>--- conformance-case
      *> id: c13n2-sum-counter-of-higher-footing-85
      *> rules: [1985-SR-XIII.3.19.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13n2-sum-counter-of-higher-footing-85-ok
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
      *> This leg: without UPON, the addend is a sum counter of a control
      *> footing higher in the hierarchy.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C29F860BAC.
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
       RD R-1 CONTROLS ARE FINAL WS-K PAGE LIMIT 20.
       01 DET-A TYPE DE LINE PLUS 1.
          02 D-A COLUMN 1 PIC 99 SOURCE WS-A.
       01 TYPE CF WS-K LINE PLUS 1.
<<        02 COLUMN 1 PIC 999 SUM F-SUM.
       01 TYPE CF FINAL LINE PLUS 1.
          02 F-SUM COLUMN 1 PIC 999 SUM WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
