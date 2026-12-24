      *>--- conformance-case
      *> id: r85-justified-on-a-group
      *> rules: [1985-SR-VI.5.6.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.6.3 SR1: "The JUSTIFIED clause can be specified
      *> only at the elementary item level."
      *> G is a group item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C26.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G JUSTIFIED RIGHT.
           05  A PIC X(5).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
