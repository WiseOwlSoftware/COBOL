      *>--- conformance-case
      *> id: picture-editing-for-in-an-alphanumeric-item-control
      *> rules: [SR-13.18.40.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of picture-editing-for-in-an-alphanumeric-item: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICFORXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99L EDITING L FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
