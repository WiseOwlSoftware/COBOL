      *>--- conformance-case
      *> id: validation-condition-name-of-a-group-justified-ok
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24,
      *>    2002-SR-13.14.2-22]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR24, of FORMATS 3 AND 4 (§2014:13.16.2 SR24,
      *> §2002:13.14.2 SR22): a condition-name may be associated with
      *> any entry except "d) A group containing items described with a
      *> JUSTIFIED or SYNCHRONIZED clause."
      *> The control of validation-condition-name-of-a-group-justified:
      *> no item of the group is JUSTIFIED. The entry of format 4 is an
      *> obsolete element from 2014 on, so its place is marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A06VJK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         88  G-COND VALUE "ABCD" IS VALID.
           05  X PIC X(2).
           05  Y PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
