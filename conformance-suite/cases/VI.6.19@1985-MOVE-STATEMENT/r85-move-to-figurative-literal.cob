      *>--- conformance-case
      *> id: r85-move-to-figurative-literal
      *> rules: [1985-SR-VI.6.19.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.19.3 SR1: "Literal-1 or the data item referenced by
      *> identifier-1 represents the sending area. The data item
      *> referenced by identifier-2 represents the receiving area."
      *> The receiving area is a data item; this MOVE names a
      *> figurative constant there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85MFIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "B".
       PROCEDURE DIVISION.
       M.
           MOVE X TO SPACE.
           STOP RUN.
