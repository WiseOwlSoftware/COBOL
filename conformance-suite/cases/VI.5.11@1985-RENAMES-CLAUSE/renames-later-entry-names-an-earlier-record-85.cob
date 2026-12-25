      *>--- conformance-case
      *> id: renames-later-entry-names-an-earlier-record-85
      *> rules: [1985-SR-VI.5.11.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: renames-later-entry-names-an-earlier-record-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.11.3 SR2: "All RENAMES entries referring to data
      *> items within a given logical record must immediately follow the
      *> last data description entry of the associated record
      *> description entry." Two RENAMES entries follow REC2: X2 refers
      *> to an item of REC2, as it must, and X3 to an item of REC1.
      *> Fails if the compiler checks only the first RENAMES entry after
      *> a record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006RN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC1.
           05  A1 PIC XX VALUE "AB".
       66  X1 RENAMES A1.
       01  REC2.
           05  B1 PIC XX VALUE "EF".
           05  B2 PIC XX VALUE "GH".
       66  X2 RENAMES B1.
<<     66  X3 RENAMES A1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X1.
           DISPLAY X2.
           DISPLAY X3.
           STOP RUN.
