      *>--- conformance-case
      *> id: move-high-value-to-numeric-control
      *> rules: [SR-14.9.25.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of
      *> move-high-value-to-numeric:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVFNH-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       01 X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE HIGH-VALUE TO X.
           DISPLAY "DONE".
           STOP RUN.
