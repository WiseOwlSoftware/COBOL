*>--- conformance-case
*> id: literals_of_160_positions_with_doubled_quotation_marks
*> rules: [2002-SR-8.3.1.2.1.2-1, 2002-SR-8.3.1.2.4.2-1]
*> accept: [2002]
*> source-format: free
*>---
*> §2002:8.3.1.2.4.2 SR1: "The length of a national literal, excluding the separators that delimit the literal, shall be
*> greater than zero and less than or equal to 160 national character positions."
*> §2002:8.3.1.2.1.2 SR1 says the same of an alphanumeric literal and alphanumeric character positions.
*> Each literal begins and ends with a doubled quotation mark, which stands for one, with 158 letters and digits between
*> them: 160 character positions, and 162 characters between its delimiters in the source.
*> Fails if the limit is applied to the characters of the source, or if the last position is lost.
IDENTIFICATION DIVISION.
PROGRAM-ID. LIT160.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC N(160) USAGE NATIONAL.
01 A PIC X(160).
PROCEDURE DIVISION.
MAIN-P.
    MOVE N"""ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMN""" TO N.
    IF N (1:2) = N'"A' DISPLAY "NATIONAL FIRST" ELSE DISPLAY "NATIONAL FIRST BAD".
    IF N (159:2) = N'N"' DISPLAY "NATIONAL LAST" ELSE DISPLAY "NATIONAL LAST BAD".
    MOVE """ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMN""" TO A.
    IF A (1:2) = '"A' DISPLAY "FIRST" ELSE DISPLAY "FIRST BAD".
    IF A (159:2) = 'N"' DISPLAY "LAST" ELSE DISPLAY "LAST BAD".
    STOP RUN.
