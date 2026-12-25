      *>--- conformance-case
      *> id: r02-inspect-converting-literal-sizes-control
      *> rules: [2002-SR-14.8.21.2-9, 2014-SR-14.9.21.2-9,
      *>    SR-14.9.22.3-9, 1985-SR-VI.6.18.3-9]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> r02-inspect-converting-literal-sizes:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02L9-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(4) VALUE "ABAB".
       PROCEDURE DIVISION.
       M.
           INSPECT V CONVERTING "AB" TO "CD".
           DISPLAY "OK"
           STOP RUN.
