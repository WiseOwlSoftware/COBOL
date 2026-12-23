*>--- conformance-case
*> id: pb7919-locale-name-reserved-word
*> rules: [SR-8.3.2.1-1, FMT-12.3.7.2]
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.3.7.2 prints "LOCALE locale-name-1 IS", and locale-name-1 is a user-defined word. DE is a reserved word (§2023:8.9) and
*> §2023:8.3.2.1 SR1 bars it: "Reserved words shall not be used as user-defined words or system-names." The message names the word.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7919DE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES. LOCALE DE IS "de-DE".
PROCEDURE DIVISION.
    STOP RUN.
