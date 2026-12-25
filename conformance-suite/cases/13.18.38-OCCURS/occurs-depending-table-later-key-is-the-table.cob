      *>--- conformance-case
      *> id: occurs-depending-table-later-key-is-the-table
      *> rules: [SR-13.18.38.3-3, 2014-SR-13.18.38.2-3,
      *>    2002-SR-13.16.36.2-3, 1985-SR-VI.5.8.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: occurs-depending-table-rules-kept
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR3, for a table of format 2: "Subsequent
      *> specification of data-name-2 shall be subordinate to the
      *> entry containing the OCCURS clause." The second key is T3
      *> itself.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF2D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R3.
<<         05  T3 OCCURS 1 TO 3 DEPENDING N ASCENDING K3 T3.
               10  K3 PIC X.
               10  L3 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
