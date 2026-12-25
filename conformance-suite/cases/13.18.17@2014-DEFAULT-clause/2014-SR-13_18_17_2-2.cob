      *>--- conformance-case
      *> id: 2014-SR-13_18_17_2-2
      *> rules: [SR-13.18.17.3-2, 2014-SR-13.18.17.2-2,
      *>    2002-SR-13.16.16.2-2]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2014-SR-13_18_17_2-2-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.17.3 SR2: "Literal-1 or the data item referenced by
      *> identifier-1 shall be valid as a sending operand for a MOVE
      *> statement specifying the subject of the entry as the receiving
      *> operand." (§2002:13.16.16.2 SR2 and §2014:13.18.17.2 SR2 say the
      *> same.)
      *> This leg (identifier-1): an alphabetic item is moved to a numeric
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DFSR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC A(2) VALUE "AB".
       01 WS-N PIC 9(2) VALUE 12.
<<     01 SUBJ PIC 9(2) DEFAULT WS-A.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
