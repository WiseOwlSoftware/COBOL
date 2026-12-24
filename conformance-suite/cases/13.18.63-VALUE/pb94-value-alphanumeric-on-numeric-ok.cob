*>--- conformance-case
*> id: pb94-value-alphanumeric-on-numeric-ok
*> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
*>    2002-SR-13.16.61.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of pb94-value-alphanumeric-on-numeric: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2EAF90182.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 99 VALUE 7.
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
