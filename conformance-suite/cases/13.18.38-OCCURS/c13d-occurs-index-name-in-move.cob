      *>--- conformance-case
      *> id: c13d-occurs-index-name-in-move
      *> rules: [SR-13.18.38.3-7, 2014-SR-13.18.38.2-7,
      *>     2002-SR-13.16.36.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-occurs-index-name-in-move-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR7: index-name-1 may be specified only as a
      *> subscript, in a PERFORM VARYING or SEARCH VARYING phrase, in
      *> a SET statement or as an operand of a relation condition.
      *> MOVE is none of these.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D408.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  R.
           05 T PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
           SET IX TO 1
<<         MOVE IX TO N
           DISPLAY "OK"
           STOP RUN.
