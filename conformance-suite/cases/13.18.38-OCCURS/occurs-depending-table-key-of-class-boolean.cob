      *>--- conformance-case
      *> id: occurs-depending-table-key-of-class-boolean
      *> rules: [SR-13.18.38.3-8, 2014-SR-13.18.38.2-8,
      *>    2002-SR-13.16.36.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: occurs-depending-table-rules-kept
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR8, for a table of format 2: "The KEY
      *> phrase shall not be specified for a data item of class
      *> boolean". K7 is a boolean item.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF2H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R7.
<<         05  T7 OCCURS 1 TO 3 DEPENDING N ASCENDING K7.
               10  K7 PIC 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
