      *>--- conformance-case
      *> id: renames-later-entry-names-an-earlier-record-85-control
      *> rules: [1985-SR-VI.5.11.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of renames-later-entry-names-an-earlier-record-85:
      *> X3 refers to an item of REC2 too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006RNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC1.
           05  A1 PIC XX VALUE "AB".
       66  X1 RENAMES A1.
       01  REC2.
           05  B1 PIC XX VALUE "EF".
           05  B2 PIC XX VALUE "GH".
       66  X2 RENAMES B1.
       66  X3 RENAMES B2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X1.
           DISPLAY X2.
           DISPLAY X3.
           STOP RUN.
