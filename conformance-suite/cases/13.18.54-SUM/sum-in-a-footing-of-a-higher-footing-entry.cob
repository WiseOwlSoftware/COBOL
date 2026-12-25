      *>--- conformance-case
      *> id: sum-in-a-footing-of-a-higher-footing-entry
      *> rules: [2002-SR-13.16.52.2-3, 2014-SR-13.18.54.2-4,
      *>    SR-13.18.54.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sum-in-a-footing-of-a-higher-footing-entry-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.52.2 SR3f (§2014:13.18.54.2 SR4f, §2023:13.18.54.3
      *> SR4f): "only the following combinations of report types of each
      *> report group are permitted: The current report group may be a
      *> control footing and data-name-1 may be defined in a detail or
      *> in a control footing associated with a lower level of control."
      *> T1 is defined in the footing of K1, the major control, and the
      *> footing of K2, the minor one, sums it. In the control the major
      *> footing sums T2 of the minor one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SMCFHI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "smcfhi.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  K1 PIC 9 VALUE 1.
       01  K2 PIC 9 VALUE 1.
       01  WA PIC 99 VALUE 5.
       REPORT SECTION.
       RD  R1 CONTROLS ARE K1 K2.
       01  D1 TYPE DE LINE PLUS 1.
           03 T3 COLUMN 1 PIC 99 SOURCE WA.
       01  TYPE CF K2 LINE PLUS 1.
           03 T2 COLUMN 1 PIC 999 SUM T3.
<<         03 COLUMN 5 PIC 999 SUM T1.
       01  TYPE CF K1 LINE PLUS 1.
           03 T1 COLUMN 1 PIC 999 SUM T2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
