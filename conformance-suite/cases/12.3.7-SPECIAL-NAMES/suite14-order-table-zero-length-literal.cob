      *>--- conformance-case
      *> id: suite14-order-table-zero-length-literal
      *> rules: [SR-12.3.7.3-11, 2014-SR-12.3.6.2-11]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_ordering_name_in_standard_compare
      *> requires: [A.3-25]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR11: "shall specify neither a
      *> symbolic-character figurative constant nor a zero-length
      *> literal."
      *> Literal-9 has length zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1BMMK3D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ORDER TABLE OT IS "".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
