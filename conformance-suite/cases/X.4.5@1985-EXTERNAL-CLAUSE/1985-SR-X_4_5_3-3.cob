      *>--- conformance-case
      *> id: 1985-SR-X_4_5_3-3
      *> rules: [1985-SR-X.4.5.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-X_4_5_3-3-control
      *> source-format: fixed
      *>---
      *> §1985:X.4.5.3 SR3: "The VALUE clause must not be used in any
      *> data description entry that includes, or is subordinate to an
      *> entry that includes, the EXTERNAL clause." The VALUE clause
      *> stands in an entry subordinate to an external record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85XEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E-REC EXTERNAL.
<<         05  E-FLD PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
