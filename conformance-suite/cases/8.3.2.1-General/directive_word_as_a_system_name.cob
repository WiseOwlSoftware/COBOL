*>--- conformance-case
*> id: directive_word_as_a_system_name
*> rules: [SR-8.3.2.1-2, 2014-SR-8.3.1.1-2, 2002-SR-8.3.1.1-2]
*> accept: {from: 2002}
*> files: [DEFINE.cpy]
*> source-format: free
*>---
*> §2023:8.3.2.1 item 2 (§2014:8.3.1.1, §2002:8.3.1.1): "Compiler-directive words, except those that are also reserved words, may be
*> used as user-defined words and system-names." DEFINE is a compiler-directive word and no reserved word; a text-name is a
*> system-name (§2023:8.3.2.3), so it names the library text of the COPY statement. The same program has a DEFINE directive and an
*> item named DEFINE. The library text displays the constant "FROM THE LIBRARY".
*> Fails if the word is reserved for the directive in the COPY statement: no library text is found or the program is refused.
>>DEFINE SWEET AS 7
IDENTIFICATION DIVISION.
PROGRAM-ID. S24DWS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 DEFINE PIC X(4) VALUE "ITEM".
PROCEDURE DIVISION.
MAIN-P.
    COPY DEFINE.
>>IF SWEET = 7
    DISPLAY DEFINE
>>END-IF
    STOP RUN.
