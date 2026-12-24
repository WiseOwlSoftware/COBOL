*>--- conformance-case
*> id: pb9180-linage-counter-qualified-by-a-symbolic-character
*> rules: [FMT-8.4.3.14.2]
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.4.3.14.2 (§2014:8.4.2.14.1, §2002:8.4.2.13.1) qualifies LINAGE-COUNTER by file-name-1 alone. SYC is a
*> symbolic-character, so the INSPECT operand is refused; read as the figurative constant SYC it would count "A".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9180E.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SYC IS 66.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRF ASSIGN TO "pb9180e.dat" ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD PRF LINAGE IS 20 LINES.
01 PR PIC X(20).
WORKING-STORAGE SECTION.
01 N PIC 9(2) VALUE 0.
01 A PIC X(8) VALUE "ABCDEFGH".
PROCEDURE DIVISION.
MAIN.
    INSPECT A TALLYING N FOR ALL LINAGE-COUNTER OF SYC
    STOP RUN.
