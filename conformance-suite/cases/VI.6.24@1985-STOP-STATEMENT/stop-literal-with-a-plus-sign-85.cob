      *>--- conformance-case
      *> id: stop-literal-with-a-plus-sign-85
      *> rules: [1985-SR-VI.6.24.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: stop-signed-literal-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.24.3 SR3: "If literal-1 is numeric, then it must be
      *> an unsigned integer." The marked line holds two STOP statements
      *> with a literal, an obsolete element, so a compiler may report
      *> the element there. The first is legal; the literal of the
      *> second has a plus sign. Fails if only a negative literal is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPPLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             STOP "Y" STOP +1
           END-IF
           DISPLAY "DONE".
           STOP RUN.
