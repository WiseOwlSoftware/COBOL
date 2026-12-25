      *>--- conformance-case
      *> id: dde-picture-on-a-renames-entry-ok
      *> rules: [2002-SR-13.14.2-8, 2014-SR-13.16.2-8, SR-13.16.3-8,
      *>    1985-SR-VI.5.3.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of dde-picture-on-a-renames-entry:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEPICRN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X.
           05  B PIC X.
       66  N RENAMES A THRU B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
