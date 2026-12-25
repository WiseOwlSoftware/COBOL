      *>--- conformance-case
      *> id: c13d-aligned-alphanumeric
      *> rules: [SR-13.18.1.3-1, 2014-SR-13.18.1.2-1,
      *>     2002-SR-13.16.1.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-aligned-alphanumeric-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.1.3 SR1: the ALIGNED clause may be specified only
      *> for a bit group item or an elementary bit data item. A is
      *> alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D561.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         05 A PIC X ALIGNED.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
