*>--- conformance-case
*> id: search_next_sentence_and_no_at_end
*> rules: [2002-GR-14.8.34.3-1, 2014-GR-14.9.34.3-1]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> §2014:14.9.34.3 GR1 (§2002:14.8.34.3 GR1): after a successful search, "if the WHEN phrase contains the NEXT
*> SENTENCE phrase, control is transferred to an implicit CONTINUE statement immediately preceding the next
*> separator period"; after an unsuccessful one without the AT END phrase and with checking not enabled, "control
*> is transferred to the end of the SEARCH statement".
*> The first SEARCH stands inside an IF statement, and a DISPLAY follows in the same sentence: a compiler that
*> takes NEXT SENTENCE as CONTINUE displays SAME SENTENCE. The second finds nothing: the statement after it in
*> the same sentence is executed, and the imperative statement of its WHEN phrase is not.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRCHNSN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T VALUE "ABC".
   05 E PIC X OCCURS 3 INDEXED BY I.
01 ONE PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    SET I TO 1
    IF ONE = 1
        SEARCH E
            AT END DISPLAY "NOTHING FOUND"
            WHEN E (I) = "B" NEXT SENTENCE
    END-IF
    DISPLAY "SAME SENTENCE".
    DISPLAY "NEXT SENTENCE".
    SET I TO 1
    IF ONE = 1
        SEARCH E
            WHEN E (I) = "Z" DISPLAY "FOUND"
        END-SEARCH
        DISPLAY "END OF THE SEARCH STATEMENT"
    END-IF.
    STOP RUN.
