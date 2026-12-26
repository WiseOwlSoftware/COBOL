*>--- conformance-case
*> id: alphabet-for-alphanumeric-national-literal-control
*> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14, 2002-SR-12.2.6.2-14]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of alphabet-for-alphanumeric-national-literal: the second literal is alphanumeric.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7EAFAK.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL FOR ALPHANUMERIC IS "XY" "A".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
