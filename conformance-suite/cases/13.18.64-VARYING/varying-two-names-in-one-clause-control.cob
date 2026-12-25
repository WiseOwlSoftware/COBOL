      *>--- conformance-case
      *> id: varying-two-names-in-one-clause-control
      *> rules: [SR-13.18.64.3-2, 2014-SR-13.18.64.2-2,
      *>    2002-SR-13.16.62.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.3 SR2 (§2014:13.18.64.2 and §2002:13.16.62.2
      *> likewise): "Data-name-1 shall not be defined elsewhere in the
      *> source element"
      *> The control of pb1306-varying-name-defined-twice-in-entry: the
      *> clause has two different data-names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503VH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "m503vh.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 OCCURS 3 STEP 3 VARYING K J FROM 2
                   SOURCE K.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE DET-A
           TERMINATE R1
           CLOSE RPT
           DISPLAY "GENERATED"
           STOP RUN.
