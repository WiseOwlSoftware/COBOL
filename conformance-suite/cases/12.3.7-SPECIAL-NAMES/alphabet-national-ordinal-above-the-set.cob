*>--- conformance-case
*> id: alphabet-national-ordinal-above-the-set
*> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14,
*>    2002-SR-12.2.6.2-14]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: suite14_alphabet_national_literal_phrases
*> source-format: free
*>---
*> §2023:12.3.7.3 SR14 c 1 (§2014:12.3.6.2 SR14 and §2002:12.2.6.2 SR14 the same): "Each numeric literal shall be an unsigned
*> integer and shall have a value within the range of one through the maximum number of characters in the native national
*> character set."
*> The ordinal position is 99999999999, more than any coded character set has: the 32 bits of a UCS-4 character give
*> 4294967296.
IDENTIFICATION DIVISION.
PROGRAM-ID. S12ALNU.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL FOR NATIONAL IS 99999999999. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
