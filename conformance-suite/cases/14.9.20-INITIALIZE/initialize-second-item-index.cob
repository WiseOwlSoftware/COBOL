      *>--- conformance-case
      *> id: initialize-second-item-index
      *> rules: [2002-SR-14.8.19.2-1, 2014-SR-14.9.19.2-1,
      *>    SR-14.9.20.3-1, 1985-SR-VI.6.17.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: initialize-index-item-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.3 SR1: "Identifier-1 shall be strongly typed or
      *> of class alphabetic, alphanumeric, boolean, message-tag,
      *> national, numeric, object, or pointer." (§2014:14.9.19.2 SR1
      *> and §2002:14.8.19.2 SR1 the same without message-tag;
      *> §1985:VI.6.17.3 SR5 bars an index data item.) INITIALIZE
      *> takes a list of identifier-1. The first, N, is numeric and
      *> the second, IDX, is an index data item. Fails if the marked
      *> line is accepted in silence, as by a compiler that checks the
      *> first operand only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INISIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX USAGE INDEX.
       01 N PIC 99 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INITIALIZE N IDX.
           DISPLAY "OK".
           STOP RUN.
