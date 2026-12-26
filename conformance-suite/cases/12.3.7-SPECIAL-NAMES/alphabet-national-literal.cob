*>--- conformance-case
*> id: alphabet-national-literal
*> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14, 2002-SR-12.2.6.2-14,
*>    SR-12.3.7.3-13, 2014-SR-12.3.6.2-13, 2002-SR-12.2.6.2-13]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: alphabet-literals-control
*> source-format: free
*>---
*> §2023:12.3.7.3 SR14 b 2: "Each noninteger literal shall be an alphanumeric literal."
*> The ALPHANUMERIC phrase is implied (SR13) and a literal is national.
IDENTIFICATION DIVISION.
PROGRAM-ID. S12ALNL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL IS "XY" N"A". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
