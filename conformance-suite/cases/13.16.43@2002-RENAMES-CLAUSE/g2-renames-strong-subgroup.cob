      *>--- conformance-case
      *> id: g2-renames-strong-subgroup
      *> rules: [2002-SR-13.16.43.2-7, 2014-SR-13.18.45.2-8,
      *>    2014-SR-13.18.57.2-3, SR-13.18.45.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2-renames-strong-subgroup-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.45.3 SR8: "None of the items within the range,
      *> including data-name-2 and data-name-3, if specified, shall be of
      *> class object, message-tag, or pointer, a strongly-typed group
      *> item, an item subordinate to a strongly-typed group item, a
      *> variable-length data item, or an occurs-depending table."
      *> (§2002:13.16.43.2 SR7 and §2014:13.18.45.2 SR8 say the same of the
      *> classes and items of their editions.)
      *> This leg: the range starts at a strongly-typed group item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REN26.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 S1 PIC X(4).
           05 S2 PIC X(4).
       01  ST2 TYPEDEF STRONG.
           05 W1 PIC X(2).
           05 SG TYPE ST.
           05 W2 PIC X(2).
       01  R TYPE ST2.
<<     66  X1 RENAMES SG OF R THRU W2 OF R.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
