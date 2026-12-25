*>--- conformance-case
*> id: user_words_of_the_armenian_row
*> rules: [2014-GR-B.3.1-T1.4]
*> accept: [2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2014:B.3.1 Table 1, the row of Armenian (0531-0556, 0561-0587): every
*> character of the row stands in a user-defined word of this program. A
*> compiler that leaves one of the characters out refuses the word that holds
*> it.
IDENTIFICATION DIVISION.
PROGRAM-ID. B31ARM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ԱԲԳԴԵԶԷԸԹԺԻԼԽԾԿՀՁՂՃՄՅՆՇՈՉՊՋ-01 PIC X(4) VALUE "A-01".
01 ՌՍՎՏՐՑՒՓՔՕՖաբգդեզէըթժիլխծկհ-02 PIC X(4) VALUE "A-02".
01 ձղճմյնշոչպջռսվտրցւփքօֆև-03 PIC X(4) VALUE "A-03".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY ԱԲԳԴԵԶԷԸԹԺԻԼԽԾԿՀՁՂՃՄՅՆՇՈՉՊՋ-01
    DISPLAY ՌՍՎՏՐՑՒՓՔՕՖաբգդեզէըթժիլխծկհ-02
    DISPLAY ձղճմյնշոչպջռսվտրցւփքօֆև-03
    STOP RUN.
