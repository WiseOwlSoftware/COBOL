      *>--- conformance-case
      *> id: c13r-synchronized-elementary-legal
      *> rules: [2002-SR-13.16.53.2-1, 2014-SR-13.18.55.2-1,
      *>     1985-SR-VI.5.13.3-1]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> The nearest legal form of the SYNCHRONIZED clause syntax rule
      *> whose violation is the flagged test
      *> c13r-synchronized-group-item-flagged: that test is this program
      *> with the clause on the group item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RSYNL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 A PIC X(4) SYNCHRONIZED.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
