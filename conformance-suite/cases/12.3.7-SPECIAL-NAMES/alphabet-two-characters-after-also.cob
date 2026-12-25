*>--- conformance-case
*> id: alphabet-two-characters-after-also
*> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14, 2002-SR-12.2.6.2-14]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: alphabet-literals-control
*> source-format: free
*>---
*> §2023:12.3.7.3 SR14 b 3: "Each alphanumeric literal, when a THROUGH or ALSO phrase is specified, shall be one character in length."
*> The literal after ALSO has two characters.
IDENTIFICATION DIVISION.
PROGRAM-ID. S12ALTA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL IS "XY" "A" ALSO "BC". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
