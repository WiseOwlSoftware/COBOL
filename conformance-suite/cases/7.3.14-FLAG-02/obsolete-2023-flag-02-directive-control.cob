      *>--- conformance-case
      *> id: obsolete-2023-flag-02-directive-control
      *> rules: [FMT-7.3.14.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of obsolete-2023-flag-02-directive: the same program
      *> with the directive FLAG-14 ALL OFF, which is no obsolete
      *> element, at the marked line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DF02C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE".
<<     >>FLAG-14 ALL OFF
           DISPLAY "AFTER".
           STOP RUN.
