*>--- conformance-case
*> id: compilation_variable_named_as_another_kind_of_word
*> rules: [SR-8.3.2.1-p2, 2014-SR-8.3.1.1-p2, 2002-SR-8.3.1.1-p2]
*> accept: {from: 2002}
*> files: [S24CVT.cpy]
*> source-format: free
*>---
*> §2023:8.3.2.1 p2 (§2014:8.3.1.1 p2, §2002:8.3.1.1 p2): "compilation-variable-names form intersecting sets with other types of
*> user-defined words, system-names, context-sensitive words, and intrinsic-function names. The same COBOL word may be used as a
*> compilation-variable-name and as one of these other types of words." Each compilation variable has the name of a word of another
*> type, and both are used:
*>  ITEM-A      a data-name,
*>  S24CVT      a text-name, a system-name (§2023:8.3.2.3): the library text displays "LIBRARY",
*>  CYCLE       the context-sensitive word of EXIT PERFORM: the loop ends its first iteration there, so ITEM-A is displayed once,
*>  UPPER-CASE  an intrinsic-function-name.
*> Fails if a directive takes the word from the text, or the other type of word hides the compilation variable: then the conditional
*> text is left out or the program is refused.
>>DEFINE ITEM-A AS 1
>>DEFINE S24CVT AS 2
>>DEFINE CYCLE AS 3
>>DEFINE UPPER-CASE AS 4
IDENTIFICATION DIVISION.
PROGRAM-ID. S24CVW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ITEM-A PIC X(4) VALUE "DATA".
01 I PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    COPY S24CVT.
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
        IF I = 1 EXIT PERFORM CYCLE END-IF
        DISPLAY ITEM-A
    END-PERFORM
    DISPLAY FUNCTION UPPER-CASE("function")
>>IF ITEM-A = 1
    DISPLAY "VARIABLE 1"
>>END-IF
>>IF S24CVT = 2
    DISPLAY "VARIABLE 2"
>>END-IF
>>IF CYCLE = 3
    DISPLAY "VARIABLE 3"
>>END-IF
>>IF UPPER-CASE = 4
    DISPLAY "VARIABLE 4"
>>END-IF
    STOP RUN.
