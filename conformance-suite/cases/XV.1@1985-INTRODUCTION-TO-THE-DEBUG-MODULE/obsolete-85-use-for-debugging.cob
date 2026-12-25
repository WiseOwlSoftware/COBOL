      *>--- conformance-case
      *> id: obsolete-85-use-for-debugging
      *> rules: [1985-GR-XV.1.1-p3]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-use-for-debugging-control
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.1.1 p3: "The Debug module is an obsolete element in
      *> Standard COBOL". Its element is the debugging section, which
      *> the USE statement makes; the clause WITH DEBUGGING MODE for
      *> debugging lines is the Nucleus module's (§1985:VI.7.1 p1). The
      *> procedure it monitors is not reached.
      *> §1985:I.1.5.2.3: "A conforming implementation of Standard
      *> COBOL must provide a warning mechanism, which optionally may
      *> be invoked by the user". The program is legal, runs, and has
      *> the element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER.
           SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DEBUG-S SECTION.
<<         USE FOR DEBUGGING ON NOT-REACHED-P.
       DEBUG-P.
           DISPLAY "DEBUG".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       NOT-REACHED-P.
           DISPLAY "NO".
