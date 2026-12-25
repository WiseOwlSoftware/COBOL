      *>--- conformance-case
      *> id: suite14-dynamic-length-without-picture
      *> rules: [SR-13.18.19.3-1, 2014-SR-13.18.19.2-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_dynamic_length_one_symbol
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:13.18.19.2 SR1 (§2023:13.18.19.3 SR1): "A PICTURE
      *> clause shall be specified for the subject of the entry." D
      *> has the DYNAMIC LENGTH clause alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DNP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  D DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN"
           STOP RUN.
