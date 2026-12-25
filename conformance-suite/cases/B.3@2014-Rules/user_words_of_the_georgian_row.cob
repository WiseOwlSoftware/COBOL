*>--- conformance-case
*> id: user_words_of_the_georgian_row
*> rules: [2014-GR-B.3.1-T1.41]
*> accept: [2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2014:B.3.1 Table 1, the row of Georgian (10A0-10C5, 10D0-10F6): every
*> character of the row stands in a user-defined word of this program. A
*> compiler that leaves one of the characters out refuses the word that holds
*> it.
IDENTIFICATION DIVISION.
PROGRAM-ID. B31GEO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ႠႡႢႣႤႥႦႧႨႩႪႫႬႭႮႯႰႱႲႳႴႵႶႷႸႹႺ-01 PIC X(4) VALUE "G-01".
01 ႻႼႽႾႿჀჁჂჃჄჅაბგდევზთიკლმნოპჟ-02 PIC X(4) VALUE "G-02".
01 რსტუფქღყშჩცძწჭხჯჰჱჲჳჴჵჶ-03 PIC X(4) VALUE "G-03".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY ႠႡႢႣႤႥႦႧႨႩႪႫႬႭႮႯႰႱႲႳႴႵႶႷႸႹႺ-01
    DISPLAY ႻႼႽႾႿჀჁჂჃჄჅაბგდევზთიკლმნოპჟ-02
    DISPLAY რსტუფქღყშჩცძწჭხჯჰჱჲჳჴჵჶ-03
    STOP RUN.
