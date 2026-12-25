      *>--- conformance-case
      *> id: renames-through-an-item-of-an-occurs-group
      *> rules: [2002-SR-13.16.43.2-3, 2014-SR-13.18.45.2-3,
      *>    SR-13.18.45.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: renames-through-an-item-of-an-occurs-group-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.43.2 SR3 (§2014:13.18.45.2 SR3): "Neither
      *> data-name-2 nor data-name-3 may have an OCCURS clause in its
      *> data description entry nor be subordinate to an item that has
      *> an OCCURS clause in its data description entry."
      *> (§2023:13.18.45.3 SR3: they shall not be subject to any OCCURS
      *> clauses.)
      *> Data-name-3 has no OCCURS clause, but the group B, to which it
      *> is subordinate, has one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNOCAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 A PIC X.
           05 D PIC X.
           05 B OCCURS 2.
              10 C PIC X.
<<     66  R RENAMES A THRU C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
