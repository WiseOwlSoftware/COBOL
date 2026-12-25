*>--- conformance-case
*> id: cobol_words_substitute
*> rules: [GR-7.3.10.4-4, FMT-7.3.10.2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:7.3.10.4 GR4: SHOW "shall be used in any syntax where"
*> DISPLAY is documented, and DISPLAY "may then be used as a
*> user-defined word within this compilation group". The second
*> program of the group writes the statement and the data-name in
*> the same way.
*> Fails if the substitution is not made, or ends with the first
*> program.
       >>COBOL-WORDS SUBSTITUTE "DISPLAY" BY "SHOW"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWSU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DISPLAY PIC X(9) VALUE "AS-A-NAME".
       PROCEDURE DIVISION.
       MAIN.
           SHOW DISPLAY.
           CALL "CWSUB2".
           STOP RUN.
       END PROGRAM CWSU.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWSUB2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DISPLAY PIC X(6) VALUE "SECOND".
       PROCEDURE DIVISION.
       MAIN.
           SHOW DISPLAY.
           GOBACK.
       END PROGRAM CWSUB2.
