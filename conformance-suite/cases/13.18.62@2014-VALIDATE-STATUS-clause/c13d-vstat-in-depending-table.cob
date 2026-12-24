      *>--- conformance-case
      *> id: c13d-vstat-in-depending-table
      *> rules: [2014-SR-13.18.62.2-3, 2002-SR-13.16.60.2-2]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: c13d-vstat-in-depending-table-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.62.2 SR3: the entry with the VALIDATE-STATUS
      *> clause shall not be subordinate to an OCCURS clause with the
      *> DEPENDING phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D487.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  R.
           05 T PIC 9 OCCURS 3.
       01  MS.
           05 G OCCURS 1 TO 3 DEPENDING N.
              10 M PIC X
<<               VALIDATE-STATUS "E" WHEN ERROR FOR T.
       PROCEDURE DIVISION.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
