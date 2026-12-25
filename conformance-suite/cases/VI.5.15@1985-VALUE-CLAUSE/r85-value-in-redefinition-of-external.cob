      *>--- conformance-case
      *> id: r85-value-in-redefinition-of-external
      *> rules: [1985-SR-VI.5.15.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-value-in-redefinition-of-external-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.3 SR4: "The VALUE clause must not be specified
      *> in any entry which is part of the description or redefinition
      *> of an external data record." EXT-FLD is part of the
      *> redefinition of an external record. The clause must not be
      *> stated in an entry below a REDEFINES clause either (VI.5.15),
      *> so no program breaks this part alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBCF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-REC PIC X(4) EXTERNAL.
       01  EXT-RED REDEFINES EXT-REC.
<<         05  EXT-FLD PIC X(4) VALUE "ABCD".
               88  EXT-HIT VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO EXT-REC.
           IF EXT-HIT DISPLAY "HIT" ELSE DISPLAY "NO HIT".
           DISPLAY "DONE".
           STOP RUN.
