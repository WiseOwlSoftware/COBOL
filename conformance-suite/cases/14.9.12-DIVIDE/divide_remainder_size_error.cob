*>--- conformance-case
*> id: divide_remainder_size_error
*> rules: [2002-GR-14.8.11.3-6, 2014-GR-14.9.11.3-6, GR-14.9.12.4-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.12.4 GR6 c) (§2014:14.9.11.3 GR6 c), §2002:14.8.11.3 GR6 c)): the remainder "is stored in the data
*> item referenced by identifier-4 unless storing the value would cause a size error condition, in which case the
*> content of identifier-4 is unchanged and execution proceeds as indicated in" the clause of the SIZE ERROR
*> phrase.
*> 98 / 20 is 4, and the remainder is 18, which R (one digit) cannot hold: the quotient is stored, R keeps 3 and
*> the SIZE ERROR phrase is executed. 98 / 24 is 4 with remainder 2, which R holds: the NOT ON SIZE ERROR phrase
*> is executed.
*> A compiler that stores the low digit of the remainder displays 8; one that leaves the quotient too displays 7.
IDENTIFICATION DIVISION.
PROGRAM-ID. DIVREMSZ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 Q PIC 99 VALUE 7.
01 R PIC 9 VALUE 3.
01 QE PIC Z9.
01 RE PIC 9.
01 RX REDEFINES RE PIC X.
PROCEDURE DIVISION.
MAIN-P.
    DIVIDE 98 BY 20 GIVING Q REMAINDER R
        ON SIZE ERROR DISPLAY "SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
    END-DIVIDE
    PERFORM SHOW
    DIVIDE 98 BY 24 GIVING Q REMAINDER R
        ON SIZE ERROR DISPLAY "SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
    END-DIVIDE
    PERFORM SHOW
    STOP RUN.
SHOW.
    MOVE Q TO QE
    MOVE R TO RE
    DISPLAY "QUOTIENT " QE " REMAINDER " RX.
