      *>--- conformance-case
      *> id: 1985-SR-VI_5_15_3-4-control
      *> rules: [1985-SR-VI.5.15.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.3 SR4: "The VALUE clause must not be specified
      *> in any entry which is part of the description or redefinition
      *> of an external data record." The program without the
      *> violation; the control of 1985-SR-VI_5_15_3-4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-REC EXTERNAL.
           05  EXT-FLD PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
