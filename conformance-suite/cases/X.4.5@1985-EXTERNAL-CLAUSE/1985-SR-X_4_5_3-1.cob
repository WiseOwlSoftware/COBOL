      *>--- conformance-case
      *> id: 1985-SR-X_4_5_3-1
      *> rules: [1985-SR-X.4.5.3-1, 1985-SR-X.4.3.3-2,
      *>    2014-SR-13.18.22.2-1]
      *> flag: {kind: syntax, at: [85, 2014]}
      *> control: 1985-SR-X_4_5_3-1-control
      *> source-format: fixed
      *>---
      *> §1985:X.4.5.3 SR1: "The EXTERNAL clause may be specified only
      *> in file description entries (see pages X-15 through X-18) or
      *> in record description entries in the Working-Storage Section
      *> (see pages X-19 through X-21)." The clause stands in a record
      *> description entry of the Linkage Section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85XCF.
       DATA DIVISION.
       LINKAGE SECTION.
<<     01  L-ITEM EXTERNAL PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
