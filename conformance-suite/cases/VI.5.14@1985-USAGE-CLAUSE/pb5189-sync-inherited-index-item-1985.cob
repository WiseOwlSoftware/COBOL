      *>--- conformance-case
      *> id: pb5189-sync-inherited-index-item-1985
      *> rules: [1985-SR-VI.5.14.3-6]
      *> flag: {kind: syntax, at: [85]}
      *> control: item-of-an-index-group-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.14.3 SR6: "The BLANK WHEN ZERO, JUSTIFIED, PICTURE,
      *> SYNCHRONIZED, and VALUE clauses must not be specified for data
      *> items whose usage is INDEX." The USAGE clause of the group
      *> applies to J (§1985:VI.5.14.4 GR1), so the usage of J is
      *> INDEX. From 2002 the clause is legal there
      *> (pb5189_sync_index_item_2002). (kb/Work PB5189.)
      *> Fails if only the USAGE clause of the entry itself is looked
      *> at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5189INH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE INDEX.
<<         05  J SYNC LEFT.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
