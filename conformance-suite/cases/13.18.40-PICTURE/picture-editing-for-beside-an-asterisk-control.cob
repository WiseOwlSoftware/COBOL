      *>--- conformance-case
      *> id: picture-editing-for-beside-an-asterisk-control
      *> rules: [SR-13.18.40.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of picture-editing-for-beside-an-asterisk: the
      *> same program with the suppression symbol the list has.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICFORASC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC ZZ9L EDITING L FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
