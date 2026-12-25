      *>--- conformance-case
      *> id: subtract-a-group-item
      *> rules: [1985-SR-VI.6.26.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: subtract-a-group-item-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.26.3 SR1: "Each identifier must refer to a numeric
      *> elementary item except that" the operands after GIVING in
      *> format 2 may be edited and those of format 3 must be group
      *> items.
      *> G is a group item of one numeric item, in format 1. In the
      *> control its elementary item is named.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  G1 PIC 99 VALUE 12.
       01  N PIC 99 VALUE 50.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SUBTRACT G FROM N.
           MOVE N TO N-E.
           DISPLAY N-E.
           STOP RUN.
