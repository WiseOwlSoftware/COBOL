*>--- conformance-case
*> id: debugging_line_of_a_contained_program_free
*> rules: [2002-SR-6.3.4-p2]
*> accept: [2002]
*> source-format: free
*>---
*> §2002:6.3.4: "A debugging line may be written as any line in a source unit after the SOURCE-COMPUTER
*> paragraph." The debugging line stands in the contained program DBGFIN, which has no SOURCE-COMPUTER
*> paragraph of its own; it stands after the paragraph of DBGFOUT, which contains it. That paragraph has
*> the WITH DEBUGGING MODE clause, so the line is compiled.
*> Fails if the paragraph, or its clause, is looked for in the program that holds the line.
IDENTIFICATION DIVISION.
PROGRAM-ID. DBGFOUT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
PROCEDURE DIVISION.
P1.
    DISPLAY "OUTER"
    CALL "DBGFIN"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. DBGFIN.
PROCEDURE DIVISION.
Q1.
>>D DISPLAY "DEBUGGING LINE"
    DISPLAY "INNER"
    EXIT PROGRAM.
END PROGRAM DBGFIN.
END PROGRAM DBGFOUT.
