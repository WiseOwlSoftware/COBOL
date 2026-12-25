      *>--- conformance-case
      *> id: strong23_external_file_status_and_relative_key
      *> rules: [GR-14.8.4.2-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of strong23-external-file-status-not-external and
      *> strong23-external-relative-key-not-external: both data items
      *> have the EXTERNAL clause.
       PROGRAM-ID. S23XCA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s23xca.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS W-RK
               FILE STATUS IS W-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL.
       01 F-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 W-RK PIC 9(4) EXTERNAL.
       01 W-ST PIC XX EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUNS"
           STOP RUN.
