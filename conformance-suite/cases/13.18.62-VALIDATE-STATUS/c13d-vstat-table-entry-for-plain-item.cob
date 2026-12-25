      *>--- conformance-case
      *> id: c13d-vstat-table-entry-for-plain-item
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7,
      *>     2002-SR-13.16.60.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-vstat-table-entry-for-plain-item-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR7: where the entry identifier-2 references
      *> is not subject to an OCCURS clause, the VALIDATE-STATUS
      *> clause shall not be in an entry that is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D479.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC 9.
           05 T PIC 9 OCCURS 3.
       01  MS.
           05 M PIC X OCCURS 3
               VALIDATE-STATUS "E" WHEN ERROR FOR
<<                 A.
       PROCEDURE DIVISION.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
