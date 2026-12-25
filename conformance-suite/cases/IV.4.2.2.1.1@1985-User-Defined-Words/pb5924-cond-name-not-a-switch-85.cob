      *>--- conformance-case
      *> id: pb5924-cond-name-not-a-switch-85
      *> rules: [1985-SR-IV.4.2.2.1.1.1-p2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-cond-name-not-a-switch-85-control
      *>---
      *> §1985:IV.4.2.2.1.1.1 p2: in the SPECIAL-NAMES paragraph "a
      *> condition-name must be assigned to the on status or off
      *> status, or both, of implementor-defined switches". The marked
      *> line assigns one to the on status of a device.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNDEVI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SUITE-DISPLAY-DEVICE IS DEV-1 ON STATUS IS DEV-ON.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NO".
           STOP RUN.
