      *>--- conformance-case
      *> id: 2014-SR-13_18_52_2-1-2
      *> rules: [2014-SR-13.18.52.2-1, SR-13.18.52.3-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-13_18_52_2-1-2-control
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:13.18.52.3 SR1 (§2014:13.18.52.2 SR1):
      *> the SIGN clause may be specified for "an alphanumeric group
      *> item, national group item, or strongly-typed group item".
      *> G is a variable-length group (it has a dynamic-length
      *> elementary item), so it is no alphanumeric group item
      *> (§2023:13.18.29.4 GR3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D52VG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  G SIGN IS LEADING SEPARATE.
           05  A PIC S9(3).
           05  D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
