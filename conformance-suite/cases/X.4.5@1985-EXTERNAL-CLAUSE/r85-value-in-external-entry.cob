      *>--- conformance-case
      *> id: r85-value-in-external-entry
      *> rules: [1985-SR-X.4.5.3-3, 1985-SR-VI.5.15.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-value-in-external-entry-control
      *> source-format: fixed
      *>---
      *> §1985:X.4.5.3 SR3: "The VALUE clause must not be used in any
      *> data description entry that includes, or is subordinate to an
      *> entry that includes, the EXTERNAL clause." The VALUE clause
      *> stands in the entry that includes the EXTERNAL clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85XFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  E-REC EXTERNAL PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
