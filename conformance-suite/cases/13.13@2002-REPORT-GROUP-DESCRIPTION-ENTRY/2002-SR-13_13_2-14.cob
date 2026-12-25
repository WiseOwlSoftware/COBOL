      *>--- conformance-case
      *> id: 2002-SR-13_13_2-14
      *> rules: [2002-SR-13.13.2-14, 2014-SR-13.15.2-14,
      *>    SR-13.15.3-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-13_13_2-14-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR14: "The PICTURE clause may be omitted for an
      *> elementary item when an alphanumeric, boolean or national
      *> literal that is not a zero-length literal is specified in the
      *> VALUE clause." The literal is numeric, so the entry needs a
      *> PICTURE clause and has none (§2002:13.13.2 SR14 and
      *> §2014:13.15.2 SR14 alike). Fails if the compiler implies a
      *> picture for any literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWPIC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWPIC.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
<<         05  COLUMN 1 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DETAIL-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
