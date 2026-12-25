*>--- conformance-case
*> id: alphabet-ordinal-with-a-sign
*> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14, 2002-SR-12.2.6.2-14]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: alphabet-literals-control
*> source-format: free
*>---
*> §2023:12.3.7.3 SR14 b 1: "Each numeric literal shall be an unsigned integer"
*> The ordinal position is written +66.
IDENTIFICATION DIVISION.
PROGRAM-ID. S12ALSG.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL IS "XY" +66. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
