      *>--- conformance-case
      *> id: c13n2-renames-over-message-tag
      *> rules: [SR-13.18.45.3-8]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: c13n2-renames-over-message-tag-ok
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.45.3 SR8: "None of the items within the range,
      *> including data-name-2 and data-name-3, if specified, shall be of
      *> class object, message-tag, or pointer, a strongly-typed group
      *> item, an item subordinate to a strongly-typed group item, a
      *> variable-length data item, or an occurs-depending table."
      *> (§2002:13.16.43.2 SR7 and §2014:13.18.45.2 SR8 say the same of the
      *> classes of their editions.)
      *> An item of class message-tag can stand inside a record only in a
      *> strong type declaration (USAGE clause), so the item is also
      *> subordinate to a strongly-typed group item, which the same rule
      *> forbids. The control is the same program without the RENAMES
      *> entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C28D1EEB3E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST TYPEDEF STRONG.
          05 S1 PIC X(8).
          05 M  USAGE MESSAGE-TAG.
          05 S2 PIC X(8).
       01 R2 TYPE ST.
<<     66 X1 RENAMES S1 OF R2 THRU S2 OF R2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
