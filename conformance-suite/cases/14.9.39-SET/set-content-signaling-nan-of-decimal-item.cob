      *>--- conformance-case
      *> id: set-content-signaling-nan-of-decimal-item
      *> rules: [SR-14.9.39.3-32, 2014-SR-14.9.35.2-32]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: set-content-signaling-nan-of-decimal-item-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR32 (§2014:14.9.35.2 SR32): "If FLOAT-INFINITY,
      *> FLOAT-NOT-A-NUMBER, or FLOAT-NOT-A-NUMBER-SIGNALING is
      *> specified, identifier-14 shall reference a data item described
      *> with a standard floating-point usage." E is a fixed-point item
      *> of usage display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSNANE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET CONTENT OF E TO FLOAT-NOT-A-NUMBER-SIGNALING
           DISPLAY "DONE"
           STOP RUN.
