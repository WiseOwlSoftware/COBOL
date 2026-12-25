      *>--- conformance-case
      *> id: 1985-SR-VI_5_9_3-5
      *> rules: [1985-SR-VI.5.9.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_5_9_3-5-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.3 SR5: "The PICTURE clause must be specified for
      *> every elementary item except an index data item or the subject
      *> of the RENAMES clause. In these cases the use of this clause
      *> is prohibited." The elementary item WS-A has no PICTURE
      *> clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBKF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
