      *>--- conformance-case
      *> id: c13d-aligned-alphanumeric-group
      *> rules: [SR-13.18.1.3-1, 2014-SR-13.18.1.2-1,
      *>     2002-SR-13.16.1.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-aligned-alphanumeric-group-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.1.3 SR1: the ALIGNED clause may be specified only
      *> for a bit group item or an elementary bit data item. H is an
      *> alphanumeric group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D562.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         05 H ALIGNED.
              10 A PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
