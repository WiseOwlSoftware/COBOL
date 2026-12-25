*>--- conformance-case
*> id: names_with_extended_letters_and_a_national_literal
*> rules: [2014-DOC-A.3-32]
*> accept: [2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2014:A.3 item 32: source code written with extended letters and national
*> literals. Two names have the extended letters Ö and ß, and a national
*> literal holds four extended letters, which the item keeps as four national
*> characters. A compiler that has no extended letters refuses the names; one
*> that reads the source as bytes finds another character in position 2.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXTNAT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 GRÖßE PIC N(4) VALUE N"ÄÖÜß".
01 ART-DER-GRÖßE PIC X(4) VALUE "WORT".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY ART-DER-GRÖßE
    IF GRÖßE = N"ÄÖÜß" DISPLAY "THE SAME CHARACTERS" END-IF
    IF GRÖßE (2:1) = N"Ö" DISPLAY "O WITH DIAERESIS" END-IF
    IF GRÖßE (2:1) = N"O" DISPLAY "PLAIN O" END-IF
    STOP RUN.
