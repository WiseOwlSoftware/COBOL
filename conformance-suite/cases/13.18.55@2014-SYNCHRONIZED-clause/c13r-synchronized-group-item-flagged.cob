      *>--- conformance-case
      *> id: c13r-synchronized-group-item-flagged
      *> rules: [2002-SR-13.16.53.2-1, 2014-SR-13.18.55.2-1,
      *>     1985-SR-VI.5.13.3-1]
      *> flag: {kind: syntax, at: [85, 2002, 2014]}
      *> control: c13r-synchronized-elementary-legal
      *> source-format: fixed
      *>---
      *> §2014:13.18.55.2 SR1 "The SYNCHRONIZED clause may be specified
      *> only for an elementary item."
      *> G is a group item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RSY01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  G SYNCHRONIZED.
           05 A PIC X(4) SYNCHRONIZED.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
