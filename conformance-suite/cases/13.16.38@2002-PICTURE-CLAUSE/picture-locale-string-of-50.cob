*>--- conformance-case
*> id: picture-locale-string-of-50
*> rules: [2002-SR-13.16.38.2-4]
*> accept: [2002]
*> source-format: free
*>---
*> The control of picture-locale-string-over-50: one 9 fewer, so the string has
*> 50 characters, the maximum of §2002:13.16.38.2 SR4.
IDENTIFICATION DIVISION.
PROGRAM-ID. PICL50.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)Z(1)99 LOCALE SIZE IS 40.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK".
    STOP RUN.
