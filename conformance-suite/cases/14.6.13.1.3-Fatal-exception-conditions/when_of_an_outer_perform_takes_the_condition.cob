*>--- conformance-case
*> id: when_of_an_outer_perform_takes_the_condition
*> rules: [GR-14.6.13.1.3-4, GR-14.6.13.1.4-2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.6.13.1.3 4) and, for a nonfatal condition, §2023:14.6.13.1.4 2): "If the executed statement is within
*> imperative-statement-1 of a PERFORM statement that contains a WHEN phrase that specifies the exception-name associated
*> with the exception condition or an exception-name of a higher level in the same hierarchy, the imperative statement in
*> the WHEN phrase is executed."
*> Each RAISE stands in imperative-statement-1 of an inner PERFORM, whose WHEN phrase names another condition, and so also
*> in imperative-statement-1 of the outer PERFORM, whose WHEN phrase names the condition. The outer phrase is executed, and
*> the USE procedure for EC-ALL, which a later item of each list gives the condition to, is not.
*>   1  EC-USER-A, nonfatal: the outer phrase leaves its PERFORM by EXIT PERFORM, and the next statement follows.
*>   2  EC-RANGE-INDEX, fatal: the run unit is terminated abnormally after the outer phrase.
*> Fails (a USE line, or no OUTER line) if only the innermost PERFORM is searched for a WHEN phrase.
>>TURN EC-USER-A EC-RANGE-INDEX CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. OUTWHEN.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-ALL.
D1-P.
    DISPLAY "USE NOT SELECTED".
END DECLARATIVES.
MAIN SECTION.
M1.
    PERFORM
        PERFORM
            DISPLAY "NONFATAL"
            RAISE EXCEPTION EC-USER-A
            DISPLAY "NOT INTERRUPTED 1"
        WHEN EC-USER-B
            DISPLAY "INNER 1"
        END-PERFORM
        DISPLAY "OUTER GOES ON 1"
    WHEN EC-USER-A
        DISPLAY "OUTER 1"
        EXIT PERFORM
    END-PERFORM
    DISPLAY "FATAL"
    PERFORM
        PERFORM
            RAISE EXCEPTION EC-RANGE-INDEX
            DISPLAY "NOT INTERRUPTED 2"
        WHEN EC-USER-B
            DISPLAY "INNER 2"
        END-PERFORM
        DISPLAY "OUTER GOES ON 2"
    WHEN EC-RANGE-INDEX
        DISPLAY "OUTER 2"
    END-PERFORM
    DISPLAY "NOT TERMINATED"
    STOP RUN.
