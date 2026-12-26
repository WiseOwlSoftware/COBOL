      *>--- conformance-case
      *> id: default-noninteger-of-an-alphanumeric-subject
      *> rules: [SR-13.18.17.3-2, 2014-SR-13.18.17.2-2,
      *>    2002-SR-13.16.16.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: default-noninteger-of-an-alphanumeric-subject-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.17.3 SR2 (§2014:13.18.17.2 SR2, §2002:13.16.16.2
      *> SR2): "Literal-1 or the data item referenced by identifier-1
      *> shall be valid as a sending operand for a MOVE statement
      *> specifying the subject of the entry as the receiving operand."
      *> MOVE WS-S TO SUBJ, a numeric noninteger item to an alphanumeric
      *> one, is not legal; MOVE SUBJ TO WS-S is. A compiler that checks
      *> the MOVE in the wrong direction accepts the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DFALNN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S PIC 9V9 VALUE 1.5.
<<     01 SUBJ PIC X(3) DEFAULT WS-S.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
