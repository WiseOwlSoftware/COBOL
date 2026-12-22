      *>--- conformance-case
      *> id: pb5577-validate-status-move
      *> rules: [SR-13.18.62.3-1, 2014-SR-13.18.62.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR1: "Literal-1 or the data item referenced by
      *> identifier-1 shall be valid as a sending operand for a MOVE
      *> statement specifying the subject of the entry as the receiving
      *> operand." A noninteger numeric literal does not move to an
      *> alphanumeric item. (kb/Work PB5577)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSMOVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9.
       01 M PIC X VALIDATE-STATUS 1.5 WHEN ERROR FOR A.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
