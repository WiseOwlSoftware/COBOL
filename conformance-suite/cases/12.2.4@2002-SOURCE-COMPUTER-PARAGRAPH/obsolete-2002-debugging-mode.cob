      *>--- conformance-case
      *> id: obsolete-2002-debugging-mode
      *> rules: [2002-GR-12.2.4.3-4]
      *> accept: [2002]
      *> flag: {kind: obsolete, at: [2002]}
      *> control: obsolete-2002-debugging-mode-control
      *> source-format: fixed
      *>---
      *> §2002:12.2.4.3 GR4: "The DEBUGGING MODE clause is an obsolete
      *> element in this International Standard".
      *> §2002:4.2.12: a warning mechanism is "to indicate use of an
      *> obsolete element". The program is legal, runs, and has the
      *> element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER.
<<         SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
