      *>--- conformance-case
      *> id: c13d-occurs-key-variable-length-group
      *> rules: [SR-13.18.38.3-9, 2014-SR-13.18.38.2-9]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-occurs-key-variable-length-group-control
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR9: data-name-2 shall not reference a
      *> variable-length group. K contains a dynamic-length item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D440.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
<<         05 T OCCURS 3 ASCENDING KEY IS K.
              10 K.
                 15 D PIC X DYNAMIC LENGTH.
              10 J PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
