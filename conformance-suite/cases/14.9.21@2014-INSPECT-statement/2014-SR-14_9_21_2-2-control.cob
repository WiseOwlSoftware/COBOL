      *>--- conformance-case
      *> id: 2014-SR-14_9_21_2-2-control
      *> rules: [2014-SR-14.9.21.2-2, 2002-SR-14.8.21.2-2,
      *>    SR-14.9.22.3-2, 1985-SR-VI.6.18.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-14_9_21_2-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B-GRPID3-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(4).
       01 G.
          05 F PIC X.
       01 CT PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT S TALLYING CT FOR ALL F
           DISPLAY "OK"
           STOP RUN.
