      *>--- conformance-case
      *> id: constant-byte-length-report-group
      *> rules: [2002-SR-13.9.2-11, 2014-SR-13.10.2-11, SR-13.10.3-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: constant-byte-length-report-group-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR11: data-name-1 (BYTE-LENGTH OF), if defined in the
      *> report section, shall reference an elementary report item.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONBLRG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "conblrg.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE LIMIT IS 10 LINES.
       01  DL TYPE DE LINE PLUS 1.
           03  EL COLUMN 1 PIC X(5) VALUE "ABCDE".
<<     01  KG CONSTANT AS BYTE-LENGTH OF DL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
