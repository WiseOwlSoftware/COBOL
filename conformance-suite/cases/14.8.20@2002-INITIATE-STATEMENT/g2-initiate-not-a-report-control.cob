      *>--- conformance-case
      *> id: g2-initiate-not-a-report-control
      *> rules: [2002-SR-14.8.20.2-1, 2014-SR-14.9.20.2-1,
      *>    SR-14.9.21.3-1, 1985-SR-XIII.4.4.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> g2-initiate-not-a-report:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INI02-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N   PIC 9 VALUE 4.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-N.
           STOP RUN.
       END PROGRAM G2INI02-C.
