*>--- conformance-case
*> id: pb4537_numeric_to_justified_keeps_low_digits
*> rules: [GR-14.9.25.4-6, GR-13.18.32.4-1, GR-14.6.8.5-p1, 2014-GR-14.9.24.3-6, 2014-GR-13.18.32.3-1,
*>    2014-GR-14.6.8.4-p1]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4537, PB4613. Fails on the fault that record is of: MOVE of a longer unsigned numeric DISPLAY item to a
*> JUSTIFIED RIGHT alphanumeric item keeps the leftmost digits.
*> §2023:14.9.25.4 6) a): "When an alphanumeric, alphanumeric-edited, national, or national-edited data item is a receiving
*> operand, alignment and any necessary space filling shall take place" as defined in 14.6.8; the unsigned numeric integer
*> sender is a valid elementary move to an alphanumeric receiver. §2023:14.6.8.5: "If the JUSTIFIED clause is specified for
*> the receiving item, alignment differs as specified in 13.18.32, JUSTIFIED clause." §2023:13.18.32.4 1): "When the
*> receiving data item is described with the JUSTIFIED clause and the sending operand is larger than the receiving data item,
*> the leftmost character positions or boolean positions of the sending operand shall be truncated." Both rules are in the
*> 2014 edition (JUSTIFIED is an original COBOL clause; `docs/VERSION_CHANGE_REFERENCE.md` records no change).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4537FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N  PIC 9(5) VALUE 12345.
01 X  PIC X(5) VALUE "12345".
01 J  PIC X(4) JUSTIFIED RIGHT.
PROCEDURE DIVISION.
    MOVE N TO J
    DISPLAY "NUMERIC [" J "]"
    MOVE X TO J
    DISPLAY "ALNUM   [" J "]"
    STOP RUN.
