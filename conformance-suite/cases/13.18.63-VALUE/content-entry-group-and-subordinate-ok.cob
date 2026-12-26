      *>--- conformance-case
      *> id: content-entry-group-and-subordinate-ok
      *> rules: [SR-13.18.63.3-36]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of content-entry-group-and-subordinate: the entry of
      *> the group is a condition-name entry (format 3), a format to which
      *> SR13 does not apply (§2023:13.18.63.3 SR24), so the marked
      *> content-validation entry may stand below the group, and the
      *> initial values of X and Y may too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CEVGSO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           88  G-BAD VALUE "ABCD".
           05  X PIC X(2) VALUE "CD".
<<             88  VALUE "AB" IS INVALID.
           05  Y PIC X(2) VALUE "EF".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X "/" Y
           STOP RUN.
