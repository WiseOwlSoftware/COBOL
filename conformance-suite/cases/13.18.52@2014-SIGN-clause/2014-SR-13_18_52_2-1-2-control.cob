      *>--- conformance-case
      *> id: 2014-SR-13_18_52_2-1-2-control
      *> rules: [2014-SR-13.18.52.2-1, SR-13.18.52.3-1]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:13.18.52.3 SR1 (§2014:13.18.52.2 SR1):
      *> the SIGN clause may be specified for "an alphanumeric group
      *> item, national group item, or strongly-typed group item".
      *> The SIGN clause stands in the entry of A here, and in the entry
      *> of a group that has no dynamic-length item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D52VGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC S9(3) SIGN IS LEADING SEPARATE.
           05  D PIC X DYNAMIC LENGTH.
       01  H SIGN IS LEADING SEPARATE.
           05  B PIC S9(3).
           05  E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
