*>--- conformance-case
*> id: all-literal-of-two-characters-moved-to-a-numeric-item
*> rules: [SR-8.3.3.6.3-3, 2014-SR-8.3.1.2.5.2-3, 2002-SR-8.3.1.2.5.2-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: all_literal_of_two_characters_moved_to_an_alphanumeric_item
*> source-format: free
*>---
*> §2023:8.3.3.6.3 SR3, §2014:8.3.1.2.5.2 SR3, §2002:8.3.1.2.5.2 SR3: "If the length of literal-1 is greater than one, it is not
*> permitted to be associated with a numeric or numeric-edited item." The literal has the length 2 and the receiving item is numeric.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24ALN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE ALL "12" TO N  *> <<
    DISPLAY "ACCEPTED"
    STOP RUN.
