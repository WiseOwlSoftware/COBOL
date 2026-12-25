      *>--- conformance-case
      *> id: r85-value-in-redefinition-of-external-control
      *> rules: [1985-SR-VI.5.15.3-4, 1985-SR-VI.5.10.3-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.3 SR4: "The VALUE clause must not be specified
      *> in any entry which is part of the description or redefinition
      *> of an external data record." The program without the
      *> violation; the control of
      *> r85-value-in-redefinition-of-external.
      *> "The VALUE clause may be specified for condition-name entries
      *> associated with such data description entries": the item of
      *> the redefinition has the condition-name EXT-HIT, true for the
      *> content of the external record. Fails if the compiler lets
      *> only the items of the record itself have one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-REC PIC X(4) EXTERNAL.
       01  EXT-RED REDEFINES EXT-REC.
           05  EXT-FLD PIC X(4).
               88  EXT-HIT VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO EXT-REC.
           IF EXT-HIT DISPLAY "HIT" ELSE DISPLAY "NO HIT".
           DISPLAY "DONE".
           STOP RUN.
