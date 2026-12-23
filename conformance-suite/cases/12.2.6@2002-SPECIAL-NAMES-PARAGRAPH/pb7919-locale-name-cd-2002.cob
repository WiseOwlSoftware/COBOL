*>--- conformance-case
*> id: pb7919-locale-name-cd-2002
*> rules: [2002-SR-8.3.1.1-1, 2002-FMT-12.2.6.1]
*> source-format: free
*> portable: unverified
*>---
*> CD is reserved at COBOL-2002 for the communication facility (§2002:8.9), so it names no locale there
*> (§2002:8.3.1.1 SR1); pb7919_locale_name_cd is the same clause at the editions that leave the word free.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7919C2.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES. LOCALE CD IS "fr-FR".
PROCEDURE DIVISION.
    STOP RUN.
