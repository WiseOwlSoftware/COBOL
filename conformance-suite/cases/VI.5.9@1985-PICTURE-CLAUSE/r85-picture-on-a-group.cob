      *>--- conformance-case
      *> id: r85-picture-on-a-group
      *> rules: [1985-SR-VI.5.9.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.9.3 SR1: "A PICTURE clause can be specified only at
      *> the elementary item level."
      *> G is a group item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C27.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G PIC X(3).
           05  A PIC X.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
