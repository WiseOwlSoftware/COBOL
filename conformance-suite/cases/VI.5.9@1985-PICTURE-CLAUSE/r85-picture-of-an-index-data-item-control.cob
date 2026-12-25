      *>--- conformance-case
      *> id: r85-picture-of-an-index-data-item-control
      *> rules: [1985-SR-VI.5.9.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.3 SR5: "The PICTURE clause must be specified for
      *> every elementary item except an index data item or the subject
      *> of the RENAMES clause. In these cases the use of this clause
      *> is prohibited." The program without the violation; the control
      *> of r85-picture-of-an-index-data-item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-I USAGE IS INDEX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
