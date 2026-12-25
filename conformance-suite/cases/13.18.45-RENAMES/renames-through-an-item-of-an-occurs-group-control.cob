      *>--- conformance-case
      *> id: renames-through-an-item-of-an-occurs-group-control
      *> rules: [2002-SR-13.16.43.2-3, 2014-SR-13.18.45.2-3,
      *>    SR-13.18.45.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of renames-through-an-item-of-an-occurs-group: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNOCABC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 A PIC X.
           05 D PIC X.
           05 B OCCURS 2.
              10 C PIC X.
       66  R RENAMES A THRU D.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
