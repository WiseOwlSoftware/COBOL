*>--- conformance-case
*> id: pb8220-call-as-nested-on-overflow
*> rules: [2002-FMT-14.8.4.1, 2014-FMT-14.9.4.1, FMT-14.9.4.2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8220. CALL literal-1 AS NESTED with ON OVERFLOW. The program-prototype format prints the ON EXCEPTION and NOT ON
*> EXCEPTION phrases and no other (§2002:14.8.4.1 and §2014:14.9.4.1 Format 3, §2023:14.9.4.2 Format 2). ON OVERFLOW is printed by
*> the on-overflow format of 2002 and 2014 alone, whose target is { identifier-1 | literal-1 } without AS. The control, with ON
*> EXCEPTION, is pb8220_call_prototype_exception.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8220C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(3) VALUE "ABC".
PROCEDURE DIVISION.
MAIN-P.
    CALL "P8220CN" AS NESTED USING X
        ON OVERFLOW DISPLAY "NOT FOUND"
    END-CALL
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8220CN.
DATA DIVISION.
LINKAGE SECTION.
01 L-X PIC X(3).
PROCEDURE DIVISION USING L-X.
P1.
    DISPLAY "SUB " L-X
    GOBACK.
END PROGRAM P8220CN.
END PROGRAM P8220C.
