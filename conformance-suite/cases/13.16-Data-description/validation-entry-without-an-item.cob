      *>--- conformance-case
      *> id: validation-entry-without-an-item
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: validation-entry-without-an-item-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR24, of formats 3 and 4 (§2014:13.16.2 SR24,
      *> §2002:13.14.2 SR22): the entries "shall immediately follow
      *> the entry describing the item with which the condition-name
      *> is associated."
      *> The entry is the first one of the section. The marked entry
      *> has the format 4, without a condition-name. A compiler that
      *> applies the rule to condition-names only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VENON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<         88  VALUE "AB" IS INVALID.
       01  A PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
