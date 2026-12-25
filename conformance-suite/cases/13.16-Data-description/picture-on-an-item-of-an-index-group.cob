      *>--- conformance-case
      *> id: picture-on-an-item-of-an-index-group
      *> rules: [SR-13.16.3-8, 2014-SR-13.16.2-8, 2002-SR-13.14.2-8,
      *>    1985-SR-VI.5.3.3-3, 1985-SR-VI.5.9.3-5,
      *>    1985-SR-VI.5.14.3-6]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "both clauses are in the text"}
      *> control: item-of-an-index-group-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.3.3 SR3: "The PICTURE clause must be specified for
      *> every elementary item except an index data item and the
      *> subject of the RENAMES clause, in which case use of this
      *> clause is prohibited." (§1985:VI.5.9.3 SR5 and §1985:VI.5.14.3
      *> SR6 say it too; the later editions keep it, §2023:13.16.3
      *> SR8.) The USAGE INDEX clause of the group applies to J
      *> (§1985:VI.5.14.4 GR1), so J is an index data item.
      *> Fails if only an entry with its own USAGE INDEX clause is
      *> refused a PICTURE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXGRPP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE INDEX.
<<         05  J PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
