*>--- conformance-case
*> id: pb7995_stop_status_function_identifier
*> rules: [SR-14.9.42.3-2, 2002-SR-14.8.38.2-2, 2014-SR-14.9.38.2-2,
*>    FMT-14.9.42.2, 2014-FMT-14.9.38.1, 2002-FMT-14.8.38.1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The status operand is identifier-1, and it "shall reference an integer data item or a data item with usage display or
*> usage national" (§2023:14.9.42.3 SR2; §2014:14.9.38.2 SR2; §2002:14.8.38.2 SR2). A function-identifier is an identifier
*> (§2023:8.4.3.1.2 Format 1) and references a temporary data item, here one of usage display, so the word FUNCTION in
*> front of it changes nothing. The other forms are an alphanumeric, an integer and a national intrinsic function and the
*> function-identifier written without the word FUNCTION.
*> WHY IT CAN FAIL: a status phrase that takes only a data-name refuses the source; one that drops the operand ends the run unit
*> with the error indication of the ERROR phrase, and the value "00" passed to the operating system is success.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB7995SF.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X(2).
PROCEDURE DIVISION RETURNING R.
MAIN-F.
    DISPLAY "STATUS FUNCTION" MOVE "00" TO R
    GOBACK.
END FUNCTION PB7995SF.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB7995S.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB7995SF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    EVALUATE N
        WHEN 2 STOP RUN WITH ERROR STATUS PB7995SF
        WHEN 3 STOP RUN WITH NORMAL STATUS FUNCTION UPPER-CASE("07")
        WHEN 4 STOP RUN WITH ERROR STATUS FUNCTION INTEGER(7.5)
        WHEN 5 STOP RUN WITH ERROR STATUS FUNCTION NATIONAL-OF("07")
    END-EVALUATE
    STOP RUN WITH ERROR STATUS FUNCTION PB7995SF.
END PROGRAM PB7995S.
