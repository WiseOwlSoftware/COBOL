      *>--- conformance-case
      *> id: renames-second-entry-after-another-record
      *> rules: [2002-SR-13.16.43.2-2, 2014-SR-13.18.45.2-2,
      *>    SR-13.18.45.3-2, 1985-SR-VI.5.11.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: renames-second-entry-after-another-record-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.43.2 SR2 (§2014:13.18.45.2 SR2, §2023:13.18.45.3
      *> SR2, §1985:VI.5.11.3 SR2): "All RENAMES entries referring to
      *> data items within a given record shall immediately follow the
      *> last data description entry of the associated record
      *> description entry." RN1 follows REC1, as it must; RN2 refers
      *> to an item of REC1 too and follows REC2.
      *> Fails if the compiler checks the place of the first RENAMES
      *> entry of a record only, and adds a later one to that record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M901RNF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC1.
           05  A1 PIC XX VALUE "AB".
           05  A2 PIC XX VALUE "CD".
       66  RN1 RENAMES A1.
       01  REC2.
           05  B1 PIC XX VALUE "EF".
           05  B2 PIC XX VALUE "GH".
<<     66  RN2 RENAMES A2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY RN1.
           DISPLAY RN2.
           STOP RUN.
