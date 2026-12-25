      *>--- conformance-case
      *> id: obsolete-2023-move-all-digits-integer
      *> rules: [SR-14.9.25.3-5]
      *> accept: {from: 2023}
      *> flag: {kind: obsolete, at: {from: 2023}}
      *> control: obsolete-2023-move-all-digits-integer-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.3 SR5: moving "an ALL "literal" figurative
      *> constant containing only digits" to an integer numeric item is
      *> legal and "an obsolete feature". No control reaches the
      *> statement.
      *> §2023:4.2.13: a warning mechanism is "to indicate use of an
      *> obsolete element". The program is legal, runs, and has the
      *> element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       NOT-REACHED-P.
<<         MOVE ALL "1" TO N.
