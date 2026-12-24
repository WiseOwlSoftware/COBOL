*>--- conformance-case
*> id: suite14_comment_lines_among_directives
*> rules: [SR-6.4.4.2-p1, 2014-SR-6.4.3.1-p1, 2002-SR-6.3.3.1-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2014:6.4.3.1 p1: "A comment line may be written as any line in a compilation group."
*> Comment lines stand before the program, inside an EVALUATE directive, inside a REPLACE statement
*> and after the end marker. None is read as text.
*> a comment line before the first line of the program
IDENTIFICATION DIVISION.
PROGRAM-ID. W1T0NZOL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X VALUE "A".
PROCEDURE DIVISION.
MAIN-P.
>>DEFINE V AS 2
>>EVALUATE V
*> a comment line before the first WHEN
>>WHEN 1
        DISPLAY "ONE"
*> >>WHEN 2 in a comment line is no directive
>>WHEN 2
*> a comment line in the selected text
        DISPLAY "TWO".
>>END-EVALUATE
    REPLACE ==XX==
*> a comment line in a REPLACE statement
        BY ==DISPLAY==.
*> DISPLAY "COMMENT"
    XX A
    STOP RUN.
END PROGRAM W1T0NZOL.
*> a comment line after the end marker
