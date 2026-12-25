*>--- conformance-case
*> id: concat_result_by_argument_class_and_usage
*> rules: [RV-15.18.1-T1.1, RV-15.18.1-T1.2, RV-15.18.1-T1.3,
*>    RV-15.18.1-T1.4, RV-15.18.1-T1.5, RV-15.18.1-T1.6, FMT-15.18.2,
*>    AR-15.18.3-2, RV-15.18.4-2, RV-15.18.4-3, RV-15.18.4-4,
*>    AR-15.18.3-1, RV-15.6-T21.12, RV-15.18.4-1, AR-15.18.3-3]
*> accept: {from: 2023}
*> source-format: free
*>---
*> One line for each argument type of the table in §2023:15.18.1.
*> Arguments that are all alphabetic give an alphabetic value: an
*> alphabetic item takes it, and pb59-concat-alphabetic-to-boolean
*> shows that a boolean item does not. Alphanumeric, boolean usage
*> display and numeric usage display arguments give an alphanumeric
*> one: NATIONAL-OF takes it, and takes no boolean, numeric or national
*> argument (§2023:15.66.3 AR1). Boolean and numeric arguments of usage
*> national give a national one, which DISPLAY-OF demands
*> (§2023:15.26.3 AR1).
*> §2023:15.18.4 RV1 and RV4: the characters of each argument follow
*> those of the one before, however many there are.
*> Fails if a boolean or numeric argument gives its own class to the
*> value, if a national one gives an alphanumeric value, or if an
*> argument is left out or misplaced.
IDENTIFICATION DIVISION.
PROGRAM-ID. CATTYPES.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A1 PIC A(2) VALUE "AB".
01 A2 PIC A(3) VALUE "CD".
01 A-TO PIC A(5).
01 X1 PIC X(3) VALUE "X1".
01 B1 PIC 1(2) USAGE DISPLAY VALUE B"10".
01 B2 PIC 1(3) USAGE DISPLAY VALUE B"011".
01 N1 PIC 9(3) USAGE DISPLAY VALUE 7.
01 BN PIC 1(3) USAGE NATIONAL VALUE B"110".
01 NN PIC 9(3) USAGE NATIONAL VALUE 42.
01 NAT PIC N(12).
01 X PIC X(12).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION CONCAT(A1 A2) TO A-TO
    DISPLAY "ALPHABETIC      [" A-TO "]"
    MOVE FUNCTION NATIONAL-OF(FUNCTION CONCAT(X1 A1)) TO NAT
    MOVE FUNCTION DISPLAY-OF(NAT) TO X
    DISPLAY "ALPHANUMERIC    [" X "]"
    MOVE FUNCTION NATIONAL-OF(FUNCTION CONCAT(B1 B2)) TO NAT
    MOVE FUNCTION DISPLAY-OF(NAT) TO X
    DISPLAY "BOOLEAN DISPLAY [" X "]"
    MOVE FUNCTION NATIONAL-OF(FUNCTION CONCAT(N1 5)) TO NAT
    MOVE FUNCTION DISPLAY-OF(NAT) TO X
    DISPLAY "NUMERIC DISPLAY [" X "]"
    MOVE FUNCTION DISPLAY-OF(FUNCTION CONCAT(BN BN)) TO X
    DISPLAY "BOOLEAN NATIONAL[" X "]"
    MOVE FUNCTION DISPLAY-OF(FUNCTION CONCAT(NN NN)) TO X
    DISPLAY "NUMERIC NATIONAL[" X "]"
    MOVE FUNCTION DISPLAY-OF(FUNCTION CONCAT(N"N" BN NN N"." )) TO X
    DISPLAY "NATIONAL        [" X "]"
    DISPLAY "FIVE            [" FUNCTION CONCAT("<", X1, B1, N1, ">")
        "]"
    STOP RUN.
