      *>--- conformance-case
      *> id: archaic-2023-exit-program
      *> rules: [FMT-14.9.14.2]
      *> accept: {from: 2023}
      *> flag: {kind: archaic, at: {from: 2023}}
      *> control: archaic-2023-exit-program-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.2: "The Program format of the EXIT statement is
      *> an archaic feature." In a program no run unit calls it is as
      *> CONTINUE.
      *> §2023:4.2.12: a warning mechanism is "to indicate use of an
      *> archaic language element". The program is legal, runs, and has
      *> the element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       PROCEDURE DIVISION.
       MAIN-P.
<<         EXIT PROGRAM.
           DISPLAY "OK".
           STOP RUN.
