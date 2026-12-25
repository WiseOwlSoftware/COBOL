      *>--- conformance-case
      *> id: r02-inspect-replacing-literal-sizes-control
      *> rules: [2002-SR-14.8.21.2-6, 2014-SR-14.9.21.2-6,
      *>    SR-14.9.22.3-6, 1985-SR-VI.6.18.3-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> r02-inspect-replacing-literal-sizes:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02L6-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(4) VALUE "ABAB".
       PROCEDURE DIVISION.
       M.
           INSPECT V REPLACING ALL "AB" BY "CD".
           DISPLAY "OK"
           STOP RUN.
