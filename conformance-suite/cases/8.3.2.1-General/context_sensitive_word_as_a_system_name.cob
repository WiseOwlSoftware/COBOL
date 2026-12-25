*>--- conformance-case
*> id: context_sensitive_word_as_a_system_name
*> rules: [SR-8.3.2.1-3, 2014-SR-8.3.1.1-3, 2002-SR-8.3.1.1-3]
*> accept: {from: 2002}
*> files: [CYCLE.cpy]
*> source-format: free
*>---
*> §2023:8.3.2.1 item 3 (§2014:8.3.1.1, §2002:8.3.1.1): "Context-sensitive words may be used as user-defined words and system-names
*> in contexts other than the language construct in which they are defined." CYCLE is context-sensitive in the EXIT statement
*> (§2023:8.10); a text-name is a system-name (§2023:8.3.2.3), so it names the library text of the COPY statement.
*> The library text stands in the loop before an EXIT PERFORM CYCLE statement, where the word has its own meaning: the text is
*> displayed in each of the two iterations, and the last DISPLAY of the loop is reached in the second one only.
*> Fails if CYCLE is taken from the programmer everywhere, or if its use as a text-name takes it from the EXIT statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24CWS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 I PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
        COPY CYCLE.
        IF I = 1
            EXIT PERFORM CYCLE
        END-IF
        DISPLAY "SECOND ITERATION"
    END-PERFORM
    STOP RUN.
