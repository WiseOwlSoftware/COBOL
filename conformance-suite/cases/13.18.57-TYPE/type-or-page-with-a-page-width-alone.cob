      *>--- conformance-case
      *> id: type-or-page-with-a-page-width-alone
      *> rules: [2002-SR-13.16.55.2-12, 2014-SR-13.18.57.2-12,
      *>    SR-13.18.57.3-12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: type-control-heading-with-a-page-width-alone
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR12: "PAGE HEADING and PAGE FOOTING and the OR
      *> PAGE phrase are allowed only if a PAGE clause that defines the page
      *> limit is specified in the report description entry."
      *> The PAGE clause here gives the page width, 80 columns, and no page
      *> limit. The marked line holds both entries that the rule relates.
      *> Fails if a PAGE clause of any kind is enough for OR PAGE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYORWID.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "TYORWID.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       REPORT SECTION.
<<     RD  R1 CONTROL CX PAGE 80 COLUMNS. 01 TYPE CH CX OR PAGE
               LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "F".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
