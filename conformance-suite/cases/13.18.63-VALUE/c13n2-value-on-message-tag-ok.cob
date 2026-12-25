      *>--- conformance-case
      *> id: c13n2-value-on-message-tag-ok
      *> rules: [SR-13.18.63.3-9]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> The control of c13n2-value-on-message-tag: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2VMTK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
