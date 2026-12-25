*>--- conformance-case
*> id: cobol_words_substitute
*> rules: [GR-7.3.10.4-4, FMT-7.3.10.2]
*> accept: {from: 2023}
*> source-format: free
*>---
       >>COBOL-WORDS SUBSTITUTE "DISPLAY" BY "SHOW"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWSU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DISPLAY PIC X(9) VALUE "AS-A-NAME".
       PROCEDURE DIVISION.
       MAIN.
           SHOW DISPLAY.
           STOP RUN.
