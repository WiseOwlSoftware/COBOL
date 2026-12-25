      *>--- conformance-case
      *> id: obsolete-2002-debugging-line-fixed
      *> rules: [2002-GR-6.2.7-p3, 2002-SR-6.1.2.1-8]
      *> accept: [2002]
      *> flag: {kind: obsolete, at: [2002]}
      *> control: obsolete-2002-debugging-line-fixed-control
      *> source-format: fixed
      *>---
      *> §2002:6.2.7 p3: "A debugging line is an obsolete element in
      *> this International Standard". No DEBUGGING MODE clause is
      *> given, so the line is a comment line.
      *> §2002:4.2.12: a warning mechanism is "to indicate use of an
      *> obsolete element". The program is legal, runs, and has the
      *> element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       PROCEDURE DIVISION.
       MAIN-P.
<<    D    DISPLAY "DEBUG".
           DISPLAY "OK".
           STOP RUN.
