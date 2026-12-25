*>--- conformance-case
*> id: national_literal_forms_compared
*> rules: [FMT-8.3.3.5.2, 2014-FMT-8.3.1.2.4.1]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:8.3.3.5.2. Format 1: N"..." and N'...', with one, several or no character, with the other quotation symbol inside and with
*> the own one doubled (§2023:8.3.3.5.3 SR3). Format 2: NX"..." and NX'...', with or without digits. What a national literal holds is
*> seen character by character and through LENGTH. How many digits a character has is the implementor's (SR5), so the hexadecimal forms have
*> 8 digits, two characters of 4 or one of 8, and are compared with each other only.
*> Fails if a form is refused, or if its value is not the characters between the separators.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8NAT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N4 PIC N(4).
01 H1 PIC N(4).
01 H2 PIC N(4).
01 L PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE N"AB'D" TO N4
    IF N4(1:1) = N"A" AND N4(2:1) = N"B" AND N4(3:1) = N"'" AND N4(4:1) = N"D"
        DISPLAY "APOSTROPHE INSIDE"
    ELSE
        DISPLAY "APOSTROPHE INSIDE WRONG"
    END-IF
    MOVE N'AB"D' TO N4
    IF N4(1:1) = N"A" AND N4(2:1) = N"B" AND N4(3:1) = N'"' AND N4(4:1) = N"D"
        DISPLAY "QUOTATION MARK INSIDE"
    ELSE
        DISPLAY "QUOTATION MARK INSIDE WRONG"
    END-IF
    MOVE N"A""CD" TO N4
    IF N4(1:1) = N"A" AND N4(2:1) = N'"' AND N4(3:1) = N"C" AND N4(4:1) = N"D"
        DISPLAY "QUOTATION MARK DOUBLED"
    ELSE
        DISPLAY "QUOTATION MARK DOUBLED WRONG"
    END-IF
    MOVE N'A''CD' TO N4
    IF N4(1:1) = N"A" AND N4(2:1) = N"'" AND N4(3:1) = N"C" AND N4(4:1) = N"D"
        DISPLAY "APOSTROPHE DOUBLED"
    ELSE
        DISPLAY "APOSTROPHE DOUBLED WRONG"
    END-IF
    MOVE N"E" TO N4
    IF N4(1:1) = N"E" AND N4(2:1) = N" " AND N4(3:1) = N" " AND N4(4:1) = N" "
        DISPLAY "ONE CHARACTER"
    ELSE
        DISPLAY "ONE CHARACTER WRONG"
    END-IF
    MOVE FUNCTION LENGTH(N"ABCDE") TO L
    DISPLAY "LENGTH " L
    MOVE FUNCTION LENGTH(N"") TO L
    DISPLAY "LENGTH " L
    MOVE FUNCTION LENGTH(N'') TO L
    DISPLAY "LENGTH " L
    MOVE NX"00410042" TO H1
    MOVE NX'00410042' TO H2
    IF H1 = H2 DISPLAY "HEX ALIKE" ELSE DISPLAY "HEX DIFFER" END-IF
    MOVE NX'00430044' TO H2
    IF H1 = H2 DISPLAY "HEX ALIKE" ELSE DISPLAY "HEX DIFFER" END-IF
    MOVE FUNCTION LENGTH(NX"") TO L
    DISPLAY "LENGTH " L
    MOVE FUNCTION LENGTH(NX'') TO L
    DISPLAY "LENGTH " L
    STOP RUN.
