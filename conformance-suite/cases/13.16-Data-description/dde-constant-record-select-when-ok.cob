      *>--- conformance-case
      *> id: dde-constant-record-select-when-ok
      *> rules: [2014-SR-13.16.2-13, SR-13.16.3-13]
      *> accept: {from: 2014}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> The control of dde-constant-record-select-when:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDECRSW-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C SELECT WHEN C-A.
           05  X PIC X VALUE "A".
               88  C-A VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
