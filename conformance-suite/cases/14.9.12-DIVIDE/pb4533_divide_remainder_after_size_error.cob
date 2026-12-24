*>--- conformance-case
*> id: pb4533_divide_remainder_after_size_error
*> rules: [GR-14.9.12.4-6, GR-14.9.12.4-7, 2014-GR-14.9.11.3-7, 2014-GR-14.9.11.3-6]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4533, PB4613. Fails on the fault that record is of: DIVIDE ... REMAINDER stores the remainder when the quotient
*> has a size error.
*> §2023:14.9.12.4 6) (DIVIDE formats 4 and 5): "b) The quotient is then formed as specified in General rule 1 and stored in
*> identifier-3 as specified in 14.7.7, Arithmetic statements. c) If the size error condition is not raised, a subsidiary
*> quotient is developed that is signed and derived from the quotient by truncation of digits at the least significant end
*> and that has the same number of digits and the same decimal point location as the data item referenced by identifier-3.
*> The remainder is calculated as indicated in General rule 7 and is stored in the data item referenced by identifier-4 ...".
*> §2023:14.9.12.4 7) defines the remainder from that subsidiary quotient: "the remainder is the result of the arithmetic
*> expression (dividend - (subsidiary-quotient * divisor))". The quotient 142 does not fit PIC 99, so the size error
*> condition is raised and Q is unchanged (the ON SIZE ERROR phrase is specified); no subsidiary quotient is developed, so no
*> remainder is calculated or stored, and R keeps 05.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4533FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 Q PIC 99 VALUE 11.
01 R PIC 99 VALUE 5.
PROCEDURE DIVISION.
    DIVIDE 7 INTO 1000 GIVING Q REMAINDER R
        ON SIZE ERROR DISPLAY "SIZE ERROR Q=" Q " R=" R
        NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR Q=" Q " R=" R
    END-DIVIDE
    STOP RUN.
