*>--- conformance-case
*> id: pb646-national-numeric-edited-value-class-ok
*> rules: [SR-13.18.63.3-7]
*> accept: {from: 2023}
*> source-format: free
*>---
      *> The control of pb646-national-numeric-edited-value-class: the same
      *> program without the violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. C2358175C0.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-NE PIC ZZ9 USAGE NATIONAL VALUE N"  1".
PROCEDURE DIVISION.
MAIN.
           DISPLAY "DONE".
    STOP RUN.
