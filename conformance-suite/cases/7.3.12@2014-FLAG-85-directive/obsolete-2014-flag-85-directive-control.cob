      *>--- conformance-case
      *> id: obsolete-2014-flag-85-directive-control
      *> rules: [2014-FMT-7.3.12.1]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> The control of obsolete-2014-flag-85-directive: the same program
      *> with the directive FLAG-02 ALL OFF, which is no obsolete
      *> element, at the marked line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DF85C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE".
<<     >>FLAG-02 ALL OFF
           DISPLAY "AFTER".
           STOP RUN.
