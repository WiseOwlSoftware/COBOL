*>--- conformance-case
*> id: exit_leaves_when_from_any_nesting
*> rules: [FMT-14.9.14.2, GR-14.9.14.4-6, GR-14.9.14.4-7, GR-14.9.14.4-4, GR-14.9.14.4-5,
*>    FMT-14.9.28.2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.9.14.4 GR6 and GR7 name the end of "the current paragraph" and of "the current section", GR4 the end of
*> the exception-checking PERFORM, GR5 the innermost inline PERFORM. None of them asks how deep in a
*> WHEN, WHEN OTHER or WHEN COMMON phrase the statement stands, so no leg reaches a DISPLAY that starts with NO.
*>   A  EXIT PARAGRAPH in an IF in an inline PERFORM in a WHEN phrase
*>   B  EXIT PARAGRAPH in the WHEN phrase of a PERFORM written in the WHEN OTHER phrase of another
*>   C  EXIT PARAGRAPH in imperative-statement-1 of a PERFORM written in a WHEN COMMON phrase
*>   D  EXIT SECTION in the WHEN COMMON phrase of a PERFORM written in imperative-statement-1 of another
*>   E  EXIT PERFORM CYCLE, then EXIT PERFORM, of an inline PERFORM in a WHEN phrase: the phrase goes on (E-END)
*>   F  EXIT PERFORM in a WHEN phrase inside an inline PERFORM: FINALLY runs, then the next iteration
*>   G  EXIT PARAGRAPH in a WHEN phrase of a paragraph a GO TO reached: the next paragraph follows
>>TURN EC-USER-A EC-USER-B CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. WHENEXIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 I PIC 9.
01 X PIC X.
PROCEDURE DIVISION.
MAIN-S SECTION.
MAIN-P.
    PERFORM 2 TIMES PERFORM A-P DISPLAY "A-BACK" END-PERFORM
    PERFORM B-P DISPLAY "B-BACK"
    PERFORM C-P DISPLAY "C-BACK"
    PERFORM D-S DISPLAY "D-BACK"
    PERFORM E-P DISPLAY "E-BACK"
    PERFORM F-P DISPLAY "F-BACK"
    GO TO G-P.
A-P.
    PERFORM
        RAISE EXCEPTION EC-USER-A
        DISPLAY "NO-A1"
    WHEN EC-USER-A
        PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
            MOVE I TO X
            DISPLAY "A" X
            IF I = 2 EXIT PARAGRAPH END-IF
        END-PERFORM
        DISPLAY "NO-A2"
    FINALLY
        DISPLAY "NO-A3"
    END-PERFORM
    DISPLAY "NO-A4".
B-P.
    PERFORM
        RAISE EXCEPTION EC-USER-A
    WHEN EC-USER-Z
        CONTINUE
    WHEN OTHER
        PERFORM
            PERFORM RAISE-B
        WHEN EC-USER-B
            DISPLAY "B"
            EXIT PARAGRAPH
        FINALLY
            DISPLAY "NO-B1"
        END-PERFORM
        DISPLAY "NO-B2"
    FINALLY
        DISPLAY "NO-B3"
    END-PERFORM
    DISPLAY "NO-B4".
C-P.
    PERFORM
        RAISE EXCEPTION EC-USER-A
    WHEN EC-USER-A
        DISPLAY "C1"
    WHEN COMMON EXCEPTION
        PERFORM
            DISPLAY "C2"
            EXIT PARAGRAPH
        WHEN EC-USER-B
            DISPLAY "NO-C1"
        END-PERFORM
        DISPLAY "NO-C2"
    END-PERFORM
    DISPLAY "NO-C3".
E-P.
    PERFORM
        RAISE EXCEPTION EC-USER-A
        DISPLAY "E-NEXT"
    WHEN EC-USER-A
        PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
            IF I = 2 EXIT PERFORM CYCLE END-IF
            IF I = 4 EXIT PERFORM END-IF
            MOVE I TO X
            DISPLAY "E" X
        END-PERFORM
        DISPLAY "E-END"
    FINALLY
        DISPLAY "E-FIN"
    END-PERFORM.
F-P.
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
        PERFORM
            RAISE EXCEPTION EC-USER-A
            DISPLAY "NO-F1"
        WHEN EC-USER-A
            MOVE I TO X
            DISPLAY "F" X
            EXIT PERFORM
        FINALLY
            DISPLAY "F-FIN"
        END-PERFORM
        DISPLAY "F-NEXT"
    END-PERFORM.
G-P.
    PERFORM
        RAISE EXCEPTION EC-USER-A
    WHEN EC-USER-A
        DISPLAY "G"
        EXIT PARAGRAPH
    END-PERFORM
    DISPLAY "NO-G".
H-P.
    DISPLAY "END"
    STOP RUN.
RAISE-B.
    RAISE EXCEPTION EC-USER-B.
D-S SECTION.
D-P.
    PERFORM
        PERFORM
            RAISE EXCEPTION EC-USER-B
        WHEN EC-USER-B
            DISPLAY "D1"
        WHEN COMMON EXCEPTION
            DISPLAY "D2"
            EXIT SECTION
        FINALLY
            DISPLAY "NO-D1"
        END-PERFORM
        DISPLAY "NO-D2"
    WHEN EC-USER-A
        DISPLAY "NO-D3"
    FINALLY
        DISPLAY "NO-D4"
    END-PERFORM
    DISPLAY "NO-D5".
D-Q.
    DISPLAY "NO-D6".
