      *>--- conformance-case
      *> id: r85-picture-of-an-index-data-item
      *> rules: [1985-SR-VI.5.9.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-picture-of-an-index-data-item-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.3 SR5: "The PICTURE clause must be specified for
      *> every elementary item except an index data item or the subject
      *> of the RENAMES clause. In these cases the use of this clause
      *> is prohibited." The index data item WS-I has one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBLF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  WS-I USAGE IS INDEX PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
