*>--- conformance-case
*> id: word_of_basic_letters
*> rules: [GR-8.1.3.1-p2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.1.3.1, §2014:8.1.2, §2002:8.1.2: a user-defined word is made of the letters of the COBOL character repertoire.
*> The control of pb1402-not-an-annex-b-character, whose word holds the euro sign besides, and of
*> character_outside_annex_c_in_a_word, whose word holds the multiplication sign.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24BASW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PREIS PIC X(8).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.
