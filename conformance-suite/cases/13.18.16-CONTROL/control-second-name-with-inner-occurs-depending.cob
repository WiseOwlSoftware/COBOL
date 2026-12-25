      *>--- conformance-case
      *> id: control-second-name-with-inner-occurs-depending
      *> rules: [2002-SR-13.16.15.2-5, 2014-SR-13.18.16.2-5,
      *>    SR-13.18.16.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: control-second-name-with-inner-occurs-depending-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.15.2 SR5: "The entry specified by data-name-1 shall
      *> not have a variable-occurrence entry subordinate to it."
      *> (§2014:13.18.16.2 SR5, §2023:13.18.16.3 SR5: "shall not have an
      *> occurs-depending table subordinate to it.") The first control,
      *> K, complies. The second, CG, holds the table CT two levels
      *> below it, in the group CS. A compiler that checks only the
      *> first control, or only the entries directly below a control,
      *> accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTL2ODO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "ctl2odo.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  NN PIC 9 VALUE 2.
       01  K  PIC X VALUE "K".
       01  CG.
           05  CS.
               10  CT PIC X(3) OCCURS 1 TO 5 DEPENDING ON NN.
       REPORT SECTION.
<<     RD  R-1 CONTROLS ARE K CG
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
