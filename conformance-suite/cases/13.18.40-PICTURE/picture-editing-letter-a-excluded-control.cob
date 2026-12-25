      *>--- conformance-case
      *> id: picture-editing-letter-a-excluded-control
      *> rules: [SR-13.18.40.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of picture-editing-letter-a-excluded: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICEXCAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99T99 EDITING T IS ":".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
