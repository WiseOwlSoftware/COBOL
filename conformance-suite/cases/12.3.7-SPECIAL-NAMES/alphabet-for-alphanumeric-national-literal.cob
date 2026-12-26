*>--- conformance-case
*> id: alphabet-for-alphanumeric-national-literal
*> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14, 2002-SR-12.2.6.2-14]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: alphabet-for-alphanumeric-national-literal-control
*> source-format: free
*>---
*> §2023:12.3.7.3 SR14 b 2 (§2014:12.3.6.2 SR14, §2002:12.2.6.2 SR14): "Each noninteger literal shall be an alphanumeric literal."
*> The ALPHANUMERIC phrase is specified and the second literal is national. A compiler that applies the rules of an alphanumeric
*> alphabet only when neither phrase is written accepts it.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7EAFA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL FOR ALPHANUMERIC IS "XY" N"A". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
