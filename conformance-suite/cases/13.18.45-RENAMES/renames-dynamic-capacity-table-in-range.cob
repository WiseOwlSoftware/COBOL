      *>--- conformance-case
      *> id: renames-dynamic-capacity-table-in-range
      *> rules: [SR-13.18.45.3-8, 2014-SR-13.18.45.2-8]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: renames-dynamic-capacity-table-in-range-ok
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.45.3 SR8: none of the items within the range shall
      *> be "a variable-length data item". §2023:8.5.1.11.1: "The
      *> term variable-length data item refers to either a
      *> dynamic-capacity table or a dynamic-length elementary item." T,
      *> between A and C, is a dynamic-capacity table.
      *> Fails if only a dynamic-length item or an occurs-depending
      *> table in the range is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENDCT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A PIC X(2) VALUE "AB".
           05  T PIC X OCCURS DYNAMIC CAPACITY IN CAP-T
               FROM 1 TO 5.
           05  C PIC X(2) VALUE "CD".
<<     66  X1 RENAMES A THRU C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
