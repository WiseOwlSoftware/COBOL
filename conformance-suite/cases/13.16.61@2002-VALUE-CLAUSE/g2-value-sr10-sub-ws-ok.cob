      *>--- conformance-case
      *> id: g2-value-sr10-sub-ws-ok
      *> rules: [2002-SR-13.16.61.2-10, 2014-SR-13.18.44.2-9,
      *>    2014-SR-13.18.63.2-11, SR-13.18.63.3-12,
      *>    1985-GR-VI.5.15.6-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of g2-value-sr10-sub-ws: the same program without the
      *> violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C25ADB005A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05 A1 PIC X(2).
           05 A2 REDEFINES A1.
              10 A3 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
