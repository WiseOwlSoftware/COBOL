*>--- conformance-case
*> id: pb555-false-in-collated-range-ok
*> rules: [SR-13.18.63.3-27, SR-13.18.63.3-32,
*>    2014-SR-13.18.63.2-22, 2002-SR-13.16.61.2-19,
*>    2014-SR-13.18.63.2-21, 2002-SR-13.16.61.2-18]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of pb555-false-in-collated-range: the same program
      *> without the violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. C28741E423.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET MYALPH IS "Z" "Y" "X" "A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CV PIC X VALUE "Y".
   88 CN VALUE "Z" THRU "X" IN MYALPH WHEN SET TO FALSE IS "A".
PROCEDURE DIVISION.
    IF CN DISPLAY "Y" ELSE DISPLAY "N" END-IF.
    STOP RUN.
