      *>--- conformance-case
      *> id: stop-signed-literal-85
      *> rules: [1985-SR-VI.6.24.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: stop-signed-literal-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.24.3 SR3. The marked line holds two STOP statements
      *> with a literal, an obsolete element, so a compiler may report
      *> the element there. The first is legal; the literal of the
      *> second is numeric and signed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPSGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             STOP "Y" STOP -1
           END-IF
           DISPLAY "DONE".
           STOP RUN.
