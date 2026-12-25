      *>--- conformance-case
      *> id: occurs-dynamic-table-key-of-class-boolean
      *> rules: [SR-13.18.38.3-8, 2014-SR-13.18.38.2-8]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: occurs-dynamic-table-rules-kept
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR8, for a table of format 4: "The KEY
      *> phrase shall not be specified for a data item of class
      *> boolean". K7 is a boolean item.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF4H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R7.
<<         05  T7 OCCURS DYNAMIC TO 3 ASCENDING K7.
               10  K7 PIC 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
