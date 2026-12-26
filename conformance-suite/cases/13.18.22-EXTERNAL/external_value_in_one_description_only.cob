*>--- conformance-case
*> id: external_value_in_one_description_only
*> rules: [GR-13.18.22.4-6]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:13.18.22.4 GR6: "the VALUE clause specification, if any, for
*> each record name of the associated record description entries shall
*> be identical". The external record XV has the clause VALUE "ABCD" in
*> the calling program and no VALUE clause in P7B3EXA, so the two are
*> not identical: the CALL statement sets EC-EXTERNAL-FORMAT-CONFLICT
*> to exist and is not successful (§2023:14.9.4.4 GR3). XN has no VALUE
*> clause in either program that describes it, and the CALL of P7B3EXB
*> is successful.
*> Fails if two descriptions are compared only when both have a VALUE
*> clause, or if a record without the clause is always a conflict.
>>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. P7B3EXT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XV PIC X(4) IS EXTERNAL VALUE "ABCD".
01 XN PIC X(4) IS EXTERNAL.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "VALUE IN ONE"
    CALL "P7B3EXA"
        ON EXCEPTION DISPLAY FUNCTION EXCEPTION-STATUS
        NOT ON EXCEPTION DISPLAY "SUCCESSFUL"
    END-CALL
    DISPLAY "VALUE IN NONE"
    CALL "P7B3EXB"
        ON EXCEPTION DISPLAY FUNCTION EXCEPTION-STATUS
        NOT ON EXCEPTION DISPLAY "SUCCESSFUL"
    END-CALL
    STOP RUN.
END PROGRAM P7B3EXT.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7B3EXA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XV PIC X(4) IS EXTERNAL.
PROCEDURE DIVISION.
SUB-P.
    GOBACK.
END PROGRAM P7B3EXA.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7B3EXB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XN PIC X(4) IS EXTERNAL.
PROCEDURE DIVISION.
SUB-P.
    GOBACK.
END PROGRAM P7B3EXB.
