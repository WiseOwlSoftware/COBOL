      *>--- conformance-case
      *> id: use-before-reporting-perform-initiate-85
      *> rules: [1985-SR-XIII.4.9.3-3]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the PERFORM and the INITIATE statement in its
      *>    range"}
      *> control: use-before-reporting-perform-initiate-85-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.9.3 SR3: GENERATE, INITIATE and TERMINATE shall
      *> not appear in a paragraph of a USE BEFORE REPORTING procedure,
      *> nor in the range of a PERFORM in one. INITIATE is in the range
      *> of the PERFORM. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWPERFI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWPERFI.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES FIRST DETAIL 3.
       01  PHG TYPE IS PAGE HEADING.
           05  LINE NUMBER IS 1.
               10  COLUMN NUMBER IS 1 PIC X(5) VALUE "TITLE".
       01  DL TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN NUMBER IS 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       PH-USE SECTION.
           USE BEFORE REPORTING PHG.
       PH-PARA.
<<         PERFORM GEN-PARA.
       ERR-USE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RPT-FILE.
       GEN-PARA.
<<         INITIATE RPT.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
