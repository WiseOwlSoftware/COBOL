      *>--- conformance-case
      *> id: destination_that_a_move_accepts
      *> rules: [SR-13.18.18.3-1, 2014-SR-13.18.18.2-1,
      *>    2002-SR-13.16.17.2-1, 2002-SR-13.16.17.2-3, 2014-SR-13.18.18.2-3, SR-13.18.18.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.18.3 SR1: "The description of the data item
      *> referenced by identifier-1 shall be such that a syntactically
      *> correct MOVE statement results when that data item is the
      *> receiving operand and the subject of the entry, qualified and
      *> subscripted where necessary, is the sending operand."
      *> The control of pb7726-destination-of-wrong-class: the same
      *> program with the violation removed (the destination is
      *> alphanumeric).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C167.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(2).
<<     01 SUBJ PIC 9(2) DESTINATION WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE SUBJ.
           STOP RUN.
