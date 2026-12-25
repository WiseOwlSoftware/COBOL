      *>--- conformance-case
      *> id: destination-alphanumeric-of-a-noninteger-item
      *> rules: [SR-13.18.18.3-1, 2014-SR-13.18.18.2-1,
      *>    2002-SR-13.16.17.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: destination_that_a_move_accepts
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.18.3 SR1 (§2014:13.18.18.2 SR1, §2002:13.16.17.2
      *> SR1): "The description of the data item referenced by
      *> identifier-1 shall be such that a syntactically correct MOVE
      *> statement results when that data item is the receiving operand
      *> and the subject of the entry, qualified and subscripted where
      *> necessary, is the sending operand."
      *> The subject is a numeric noninteger item and the destination
      *> an alphanumeric one: MOVE SUBJ TO WS-A is not legal, MOVE WS-A
      *> TO SUBJ is. A compiler that checks the MOVE in the wrong
      *> direction accepts the entry. In the control the subject is an
      *> integer item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTDIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3).
<<     01 SUBJ PIC 9V9 DESTINATION WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE SUBJ.
           STOP RUN.
