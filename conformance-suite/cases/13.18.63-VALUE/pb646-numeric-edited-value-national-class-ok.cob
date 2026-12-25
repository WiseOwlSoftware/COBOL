*>--- conformance-case
*> id: pb646-numeric-edited-value-national-class-ok
*> rules: [SR-13.18.63.3-7, 2014-SR-13.18.63.2-4]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> The control of pb646-numeric-edited-value-national-class: the same
      *> program without the violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. C21B670826.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-DE PIC ZZ9 USAGE DISPLAY VALUE "  1".
PROCEDURE DIVISION.
MAIN.
           DISPLAY "DONE".
    STOP RUN.
