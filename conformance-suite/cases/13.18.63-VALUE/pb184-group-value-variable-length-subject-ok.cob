*>--- conformance-case
*> id: pb184-group-value-variable-length-subject-ok
*> rules: [SR-13.18.63.3-1, 2014-SR-13.18.63.2-1]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
      *> The control of pb184-group-value-variable-length-subject: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C21618D1FB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GV.
          05 GB PIC X OCCURS DYNAMIC CAPACITY IN GCAP FROM 1 TO 5.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE"
           STOP RUN.
