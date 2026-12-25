*>--- conformance-case
*> id: currency-sign-alone-digit-zero
*> rules: [SR-12.3.7.3-22, 2014-SR-12.3.6.2-22,
*>    2002-SR-12.2.6.2-19]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: currency-sign-alone-control
*> source-format: free
*>---
*> §2023:12.3.7.3 SR22 (§2014:12.3.6.2 SR22 and §2002:12.2.6.2 SR19 the same): without the PICTURE SYMBOL phrase literal-7 is
*> a single character that is none of "digits 0 through 9" (a).
*> Literal-7 is the digit 0, the first of them.
IDENTIFICATION DIVISION.
PROGRAM-ID. CSADIGITB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "0". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
