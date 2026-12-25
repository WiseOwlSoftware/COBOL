      *>--- conformance-case
      *> id: g2-renames-ws-two-records
      *> rules: [SR-13.18.45.3-4, 2014-SR-13.18.45.2-4,
      *>    2002-SR-13.16.43.2-4, 1985-SR-VI.5.11.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: g2-renames-ws-two-records-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.45.3 SR4: "Data-name-2 and data-name-3 shall be names
      *> of elementary items or groups of elementary items in the same
      *> record, and shall not be the same data-name." (§2002:13.16.43.2
      *> SR4 and §2014:13.18.45.2 SR4 say the same.)
      *> This leg: data-name-3 is an item of another record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RENN5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05 A1 PIC X(2) VALUE "a1".
           05 A2 PIC X(2) VALUE "a2".
       01  B.
           05 B1 PIC X(2).
<<     66  R RENAMES A1 THRU B1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE"
           STOP RUN.
