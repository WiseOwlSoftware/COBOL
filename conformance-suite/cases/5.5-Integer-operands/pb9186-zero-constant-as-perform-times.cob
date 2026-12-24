*>--- conformance-case
*> id: pb9186-zero-constant-as-perform-times
*> rules: [SR-5.5-1, 2014-SR-5.5-1, 2002-SR-5.4-1, SR-13.10.3-2, 2014-SR-13.10.2-2, 2002-SR-13.9.2-2]
*> source-format: free
*> portable: unverified
*>---
*> §2023:5.5 1) (§2014:5.5 1), §2002:5.4 1)): an integer-n shall be nonzero unless the rules of the format specify otherwise.
*> The rules of PERFORM speak of a count that is zero for identifier-1 only (§2023:14.9.28.4 GR9), and K stands for the
*> literal 0 (§2023:13.10.4 GR1), which is integer-1.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9186K.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb9186.dat".
DATA DIVISION.
FILE SECTION.
FD F.
01 FR PIC X(5).
WORKING-STORAGE SECTION.
01 K CONSTANT AS 0.
PROCEDURE DIVISION.
MAIN.
    PERFORM K TIMES CONTINUE END-PERFORM
    STOP RUN.
