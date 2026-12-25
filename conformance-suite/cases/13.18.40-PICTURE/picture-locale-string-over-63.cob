*>--- conformance-case
*> id: picture-locale-string-over-63
*> rules: [SR-13.18.40.3-4, 2014-SR-13.18.40.2-4]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: picture-locale-string-of-63
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:13.18.40.3 SR4 and §2014:13.18.40.2 SR4, under ALL FORMATS: "The
*> maximum number of characters allowed in character-string-1 is 63."
*> The string stands in a PICTURE clause with the LOCALE phrase: Z(1) fifteen
*> times and 9999 are 64 characters and 19 digit positions.
*> A compiler that counts the characters of format 1 only takes it.
IDENTIFICATION DIVISION.
PROGRAM-ID. PICL64.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)9999 LOCALE SIZE IS 40. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK".
    STOP RUN.
