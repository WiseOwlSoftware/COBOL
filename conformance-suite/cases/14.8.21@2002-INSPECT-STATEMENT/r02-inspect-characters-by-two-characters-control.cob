      *>--- conformance-case
      *> id: r02-inspect-characters-by-two-characters-control
      *> rules: [2002-SR-14.8.21.2-7, 2014-SR-14.9.21.2-7,
      *>    SR-14.9.22.3-7, 1985-SR-VI.6.18.3-8, FMT-14.9.22.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> r02-inspect-characters-by-two-characters:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02L7-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(4) VALUE "ABAB".
       PROCEDURE DIVISION.
       M.
           INSPECT V REPLACING CHARACTERS BY "C".
           DISPLAY "OK"
           STOP RUN.
