      *>--- conformance-case
      *> id: l1c24-renames-subscripted-operand
      *> rules: [SR-13.18.45.3-7, 2014-SR-13.18.45.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: l1c24-renames-subscripted-operand-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.45.3 SR7: "Data-name-2 and data-name-3 shall not be
      *> subscripted." (§2014:13.18.45.2 SR7 says the same.)
      *> Data-name-2 is written R-A(1). A subscript can only name an
      *> element of a table, so the OCCURS rule of the same clause is
      *> broken with it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 R-A PIC X(2) OCCURS 3 TIMES.
          05 R-B PIC X(2).
<<     66 X1 RENAMES R-A(1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
