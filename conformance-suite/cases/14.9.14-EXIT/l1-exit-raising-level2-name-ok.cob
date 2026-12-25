      *>--- conformance-case
      *> id: l1-exit-raising-level2-name-ok
      *> rules: [2002-SR-14.8.13.2-3, 2014-SR-14.9.13.2-3,
      *>    SR-14.9.14.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1-exit-raising-level2-name:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGL1XR1-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING EXCEPTION
<<                 EC-BOUND-SUBSCRIPT
           END-IF.
           DISPLAY "OK".
           STOP RUN.
