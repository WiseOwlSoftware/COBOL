*>--- conformance-case
*> id: picture-locale-string-of-63
*> rules: [SR-13.18.40.3-4, 2014-SR-13.18.40.2-4]
*> accept: {from: 2014}
*> requires: [A.4.9]
*> source-format: free
*>---
*> The control of picture-locale-string-over-63: one 9 fewer, so the string has
*> 63 characters, the maximum of §2023:13.18.40.3 SR4 and §2014:13.18.40.2 SR4.
IDENTIFICATION DIVISION.
PROGRAM-ID. PICL63.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)999 LOCALE SIZE IS 40.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK".
    STOP RUN.
