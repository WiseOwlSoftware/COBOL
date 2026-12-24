      *>--- conformance-case
      *> id: c13n2-value-signed-unsigned-edited-ok
      *> rules: [SR-13.18.63.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of c13n2-value-signed-unsigned-edited: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C205F07B87.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC +ZZ9 VALUE +5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
