      *>--- conformance-case
      *> id: 2002-RV-15_42-p2
      *> rules: [2002-RV-15.41-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Type alphanumeric of LOCALE-DATE (§2002:15.41 p2): the COMPUTE
      *> uses it as an arithmetic operand, which a function of that
      *> type cannot be, and WiseOwl refuses the line at 2002 with
      *> COBOL0844.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T42.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(21).
       01 A PIC X(30).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION LOCALE-DATE("20020101")
           STOP RUN.
