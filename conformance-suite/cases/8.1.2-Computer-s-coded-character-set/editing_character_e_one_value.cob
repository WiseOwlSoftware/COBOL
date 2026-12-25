*>--- conformance-case
*> id: editing_character_e_one_value
*> rules: [GR-8.1.2-p10, 2014-GR-8.1.1-p10]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:8.1.2 p10, §2014:8.1.1 p10: "The implementor shall specify one and only one alphanumeric coded character value associated
*> with each of the following COBOL elements", among them the editing character 'E'. Which value it is, is the implementor's.
*> That it is one is shown by comparing the E that editing puts before the exponent of an item with the letter E of a literal and
*> of a data item. In +9.9E+99 the symbol E is the fifth character position, after the sign, a digit, the point and a digit.
*> (The other editing characters are in suite14_one_alphanumeric_value_of_each_element.)
*> Fails if editing inserts another character for E, the small letter for example.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24EDITE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC +9.9E+99.
01 LETTER-E PIC X VALUE "E".
PROCEDURE DIVISION.
MAIN-P.
    MOVE 1500 TO ED
    IF ED (5:1) = "E" AND ED (5:1) = LETTER-E
        DISPLAY "E ONE VALUE"
    ELSE
        DISPLAY "E SEVERAL VALUES"
    END-IF
    STOP RUN.
