      *>--- conformance-case
      *> id: multiply-by-the-digits-of-a-group
      *> rules: [1985-SR-VI.6.20.3-1, 2002-SR-14.8.25.2-1,
      *>    2014-SR-14.9.25.2-1, SR-14.9.26.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: multiply-operands-elementary-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.20.3 SR1: "Each identifier must refer to a numeric
      *> elementary item"; §2002:14.8.25.2 SR1, §2014:14.9.25.2 SR1 and
      *> §2023:14.9.26.3 SR1: "Identifier-1 and identifier-2 shall
      *> reference a data item of category numeric." Identifier-1 is the
      *> group item G, whose one item is numeric. Fails if a group item
      *> is taken for its digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  G1 PIC 99 VALUE 2.
       01  B PIC 99 VALUE 8.
       01  B-E PIC Z9.
       01  ED PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO ED.
<<         MULTIPLY G BY B.
           MOVE B TO B-E.
           DISPLAY B-E.
           STOP RUN.
