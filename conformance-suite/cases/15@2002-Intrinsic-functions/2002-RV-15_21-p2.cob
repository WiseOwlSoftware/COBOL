      *>--- conformance-case
      *> id: 2002-RV-15_21-p2
      *> rules: [2002-RV-15.28-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Type alphanumeric of EXCEPTION-STATUS (§2002:15.28 p2): the
      *> COMPUTE uses it as an arithmetic operand, which a function of
      *> that type cannot be, and WiseOwl refuses the line at 2002 with
      *> COBOL0844.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 0.
       01 A PIC X(31).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION EXCEPTION-STATUS + 1
           STOP RUN.
