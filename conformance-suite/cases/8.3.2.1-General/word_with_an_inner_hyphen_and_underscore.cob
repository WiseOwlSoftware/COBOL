*>--- conformance-case
*> id: word_with_an_inner_hyphen_and_underscore
*> rules: [SR-8.3.2.1-p1, 2014-SR-8.3.1.1-p1, 2002-SR-8.3.1.1-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb4234-leading-underscore-in-a-word and pb4234-trailing-underscore-in-a-word. §2023:8.3.2.1 p1 (§2014:8.3.1.1 p1,
*> §2002:8.3.1.1 p1) selects the characters of a word from the letters, the digits, "and the basic special characters hyphen and
*> underscore", and forbids the two only as "the first or last character". Here they stand inside the words.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24WHU.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NAME_1 PIC X(8) VALUE "ONE".
01 2-NAME__X--3 PIC X(8) VALUE "TWO".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY NAME_1
    DISPLAY 2-NAME__X--3
    STOP RUN.
