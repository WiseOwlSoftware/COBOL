*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1353-pseudo-text-delimiter-glued
*> rules: [SR-8.3.5-6]
*> portable: unverified
*>---
*> ISO §2023:8.3.5 SR6 "An opening pseudo-text delimiter shall be immediately
*> preceded by a space; a closing pseudo-text delimiter shall be
*> immediately followed by one of the separators space, comma,
*> semicolon, or period" (cite.py --check: OK §2023:8.3.5 SR6). ==XX1==BY
*> glues BY to the closing delimiter: COBOL2573 (kb/Work PB1353).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1353DG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
           REPLACE ==XX1==BY ==AAA==.
           DISPLAY XX1.
           STOP RUN.
