      *>--- conformance-case
      *> id: stop-all-literal-85
      *> rules: [1985-SR-VI.6.24.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: stop-all-literal-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.24.3 SR1. The marked line holds two STOP statements
      *> with a literal, an obsolete element, so a compiler may report
      *> the element there. The first is legal; the literal of the
      *> second is a figurative constant that begins with ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             STOP "Y" STOP ALL "X"
           END-IF
           DISPLAY "DONE".
           STOP RUN.
