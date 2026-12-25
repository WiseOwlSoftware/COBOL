      *>--- conformance-case
      *> id: external-type-at-level-77
      *> rules: [GR-13.18.22.4-2]
      *> flag: {kind: syntax, at: {from: 2023}, why: "the
      *>    level-number of the entry that has the external type is
      *>    77, which the source text shows"}
      *> control: external-type-at-level-77-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.4 GR2: "If the EXTERNAL clause is specified in
      *> a type declaration entry, any data description containing that
      *> type declaration shall be at level-number 1." The entry C has
      *> the level-number 77. T is elementary, so the entry keeps
      *> §2023:13.18.57.3 SR7. Fails if only entries that are
      *> subordinate to a group are refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTT77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF EXTERNAL PIC X(4).
<<     77  C TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "DATA" TO C
           DISPLAY C
           STOP RUN.
