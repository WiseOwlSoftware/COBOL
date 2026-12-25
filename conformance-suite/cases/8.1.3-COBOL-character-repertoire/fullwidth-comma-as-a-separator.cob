*>--- conformance-case
*> id: fullwidth-comma-as-a-separator
*> rules: [SR-8.1.3.1-p1, 2014-SR-8.1.2-p1, 2002-SR-8.1.2-p1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: comma_as_a_separator
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2023:8.1.3.1 p1, §2014:8.1.2 p1, §2002:8.1.2 p1: "COBOL words, separators, picture symbols, numeric literals, the currency sign, floating
*> format indicator characters, and the content of boolean and hexadecimal literals are defined in the COBOL character repertoire."
*> The fullwidth comma, FF0C, which is no character of the repertoire, stands on the marked line where a separator has to be: the
*> closing quotation mark of a literal is followed by a separator (§2023:8.3.5). It is not the separator comma.
*> Fails if a compiler takes it for a comma, or passes over it.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24SEPF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "A"， "B"  *> <<
    STOP RUN.
