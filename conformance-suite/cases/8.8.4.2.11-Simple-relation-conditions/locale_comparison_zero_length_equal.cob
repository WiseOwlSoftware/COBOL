*>--- conformance-case
*> id: locale_comparison_zero_length_equal
*> rules: [GR-8.8.4.2.11-p2, 2014-GR-8.8.4.1.1.8.2-p2, FMT-12.3.7.2]
*> accept: {from: 2014}
*> requires: [A.4.5, A.4.9]
*> source-format: free
*>---
*> §2014:8.8.4.1.1.8.2 p2 (locale-based comparison of national operands): "Two zero-length operands are equal." The order
*> the current locale gives two different operands is the locale's, so nothing of it is shown.
*> The program collating sequence for national is an alphabet of the LOCALE phrase, so every comparison here is
*> locale-based (§2014:8.8.4.1.1.8). D1 and D2 are dynamic-length items whose length is zero after the MOVE of a zero-length
*> literal. They are equal, and the relation condition that says otherwise is false. Before it both hold the same three
*> characters, one and the same string, equal as well. LENGTH gives the length in bytes (§2014:15.46.3 RV6), so only whether
*> it is zero is shown.
IDENTIFICATION DIVISION.
PROGRAM-ID. LOCZERO.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NL.
SPECIAL-NAMES.
    ALPHABET NL FOR NATIONAL IS LOCALE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D1 PIC N DYNAMIC LENGTH LIMIT IS 8.
01 D2 PIC N DYNAMIC LENGTH LIMIT IS 8.
PROCEDURE DIVISION.
M1.
    MOVE N"ABC" TO D1 D2
    PERFORM SHOW-LENGTH
    PERFORM COMPARE-THEM
    MOVE N"" TO D1 D2
    PERFORM SHOW-LENGTH
    PERFORM COMPARE-THEM
    STOP RUN.
SHOW-LENGTH.
    IF FUNCTION LENGTH (D1) = 0 AND FUNCTION LENGTH (D2) = 0
        DISPLAY "LENGTH ZERO"
    ELSE
        DISPLAY "LENGTH NOT ZERO"
    END-IF.
COMPARE-THEM.
    IF D1 = D2 DISPLAY " EQUAL" ELSE DISPLAY " NOT EQUAL" END-IF
    IF D1 NOT = D2 DISPLAY " UNEQUAL" ELSE DISPLAY " NOT UNEQUAL" END-IF.
