      *>--- conformance-case
      *> id: pb5577-default-move-invalid
      *> rules: [SR-13.18.17.3-2, 2014-SR-13.18.17.2-2,
      *>    2002-SR-13.16.16.2-2]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: pb5577-default-move-invalid-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.17.3 SR2: "Literal-1 or the data item referenced by
      *> identifier-1 shall be valid as a sending operand for a MOVE
      *> statement specifying the subject of the entry as the receiving
      *> operand." (§2002:13.16.16.2 SR2 and §2014:13.18.17.2 SR2 say the
      *> same.)
      *> This leg (literal-1): a numeric literal is moved to an alphabetic
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577DM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
<<        05 IN-A     PIC A(2) DEFAULT 5.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
