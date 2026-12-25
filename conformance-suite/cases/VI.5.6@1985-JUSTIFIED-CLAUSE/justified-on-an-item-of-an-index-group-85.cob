      *>--- conformance-case
      *> id: justified-on-an-item-of-an-index-group-85
      *> rules: [1985-SR-VI.5.6.3-4, 1985-SR-VI.5.14.3-6]
      *> flag: {kind: syntax, at: [85],
      *>    why: "both clauses are in the text"}
      *> control: item-of-an-index-group-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.6.3 SR4: "The JUSTIFIED clause must not be specified
      *> for an index data item." The USAGE INDEX clause of the group
      *> applies to J (§1985:VI.5.14.4 GR1), so J is an index data item.
      *> Fails if only an entry with its own USAGE INDEX clause is
      *> refused a JUSTIFIED clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006JX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE INDEX.
<<         05  J JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
