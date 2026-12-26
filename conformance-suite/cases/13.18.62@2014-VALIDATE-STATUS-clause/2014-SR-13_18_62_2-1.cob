      *>--- conformance-case
      *> id: 2014-SR-13_18_62_2-1
      *> rules: [SR-13.18.62.3-1, 2014-SR-13.18.62.2-1,
      *>    2002-SR-13.16.60.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_62_2-1-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR1 (§2014:13.18.62.2 SR1, §2002:13.16.60.2
      *> SR1): "Literal-1 or the data item referenced by identifier-1
      *> shall be valid as a sending operand for a MOVE statement
      *> specifying the subject of the entry as the receiving operand."
      *> MOVE S TO M, a numeric noninteger item to an alphanumeric one,
      *> is not legal; MOVE M TO S is. A compiler that checks the MOVE in
      *> the wrong direction accepts the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9 VALUE 1.
       01 S PIC 9V9 VALUE 1.5.
       01 M PIC X(3) VALIDATE-STATUS
<<            S WHEN ERROR FOR A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           VALIDATE REC
           DISPLAY "OK"
           STOP RUN.
