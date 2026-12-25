*>--- conformance-case
*> id: suite14_special_character_inside_a_word
*> rules: [2014-GR-8.1.2.1-4, 2002-GR-8.1.2.1-4]
*> accept: [2002, 2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2014:8.1.2.1 GR4b bars a special character of Annex B from the first and the last place of a word. Here the micro sign, 00B5,
*> stands between two letters, which is legal: the control of pb6221-annex-b-special-character-first-in-a-word-2014 and
*> pb6221-annex-b-special-character-last-in-a-word-2014.
*> The program applies to an implementation that has extended letters and this character (§2014:8.1.2.1 GR4a).
IDENTIFICATION DIVISION.
PROGRAM-ID. S24SPCI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XµX PIC X(8).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.
