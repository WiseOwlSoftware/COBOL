*>--- conformance-case
*> id: pb557-value-on-object-reference-ok
*> rules: [SR-13.18.63.3-9, SR-13.16.3-10, 2014-SR-13.16.2-10]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> The control of pb557-value-on-object-reference: the same program
      *> without the violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. C23FC133D9.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "OK"
    STOP RUN.
