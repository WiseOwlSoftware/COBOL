*>--- conformance-case
*> id: pb8220-call-exception-then-overflow
*> rules: [1985-FMT-X.5.2.2, 2002-FMT-14.8.4.1, 2014-FMT-14.9.4.1, FMT-14.9.4.2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8220. One CALL statement with ON EXCEPTION and then ON OVERFLOW. §1985:X.5.2.2, §2002:14.8.4.1 and §2014:14.9.4.1
*> print ON OVERFLOW in Format 1 and the EXCEPTION phrases in Format 2, so no format holds both; COBOL-2023 prints no ON OVERFLOW
*> at all (§2023:14.9.4.2). Each phrase alone is pb8220_call_overflow_or_exception.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8220F.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(3) VALUE "ABC".
PROCEDURE DIVISION.
MAIN-P.
    CALL "P8220NO" USING X
        ON EXCEPTION DISPLAY "EXCEPTION"
        ON OVERFLOW DISPLAY "OVERFLOW"
    END-CALL
    STOP RUN.
END PROGRAM P8220F.
