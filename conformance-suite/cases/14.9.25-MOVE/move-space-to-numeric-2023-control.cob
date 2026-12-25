      *>--- conformance-case
      *> id: move-space-to-numeric-2023-control
      *> rules: [SR-14.9.25.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of
      *> move-space-to-numeric-2023:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVSPN23C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE ZERO TO N.
           DISPLAY "DONE".
           STOP RUN.
