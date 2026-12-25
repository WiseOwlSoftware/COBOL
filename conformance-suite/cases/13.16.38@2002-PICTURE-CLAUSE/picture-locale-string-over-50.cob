*>--- conformance-case
*> id: picture-locale-string-over-50
*> rules: [2002-SR-13.16.38.2-4]
*> flag: {kind: syntax, at: [2002]}
*> control: picture-locale-string-of-50
*> source-format: free
*>---
*> §2002:13.16.38.2 SR4, under ALL FORMATS: "The maximum number of characters
*> allowed in character-string-1 is 50."
*> The string stands in a PICTURE clause with the LOCALE phrase: Z(1) twelve
*> times and 999 are 51 characters and 15 digit positions.
*> A compiler that counts the characters of format 1 only, or has the 63 of 2014
*> for its limit, takes it.
IDENTIFICATION DIVISION.
PROGRAM-ID. PICL51.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)999 LOCALE SIZE IS 40. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK".
    STOP RUN.
