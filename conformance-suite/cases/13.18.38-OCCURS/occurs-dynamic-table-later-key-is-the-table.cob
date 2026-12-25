      *>--- conformance-case
      *> id: occurs-dynamic-table-later-key-is-the-table
      *> rules: [SR-13.18.38.3-3, 2014-SR-13.18.38.2-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: occurs-dynamic-table-rules-kept
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR3, for a table of format 4: "Subsequent
      *> specification of data-name-2 shall be subordinate to the
      *> entry containing the OCCURS clause." The second key is T3
      *> itself.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF4D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R3.
<<         05  T3 OCCURS DYNAMIC TO 3 ASCENDING K3 T3.
               10  K3 PIC X.
               10  L3 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
