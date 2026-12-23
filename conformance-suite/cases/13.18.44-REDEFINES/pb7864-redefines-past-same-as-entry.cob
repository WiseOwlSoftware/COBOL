      *>--- conformance-case
      *> id: pb7864-redefines-past-same-as-entry
      *> rules: [SR-13.18.44.3-10, 2002-SR-13.16.42.2-11,
      *>     2014-SR-13.18.44.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7864. The bound of
      *> pb7864_redefines_past_based_entries: K is described by SAME AS
      *> a plain item, so it is a data item with storage of its own, a
      *> new storage area between A and its redefinition (2002
      *> 13.16.42.2 SR11, 2014 13.18.44.2 SR10, 2023 13.18.44.3 SR10).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7864R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X.
       01 A PIC X(2) VALUE "ab".
       01 K SAME AS S.
       01 B REDEFINES A PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY B.
           STOP RUN.
