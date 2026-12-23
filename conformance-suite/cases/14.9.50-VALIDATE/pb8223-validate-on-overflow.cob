*>--- conformance-case
*> id: pb8223-validate-on-overflow
*> rules: [2002-FMT-14.8.46.1, FMT-14.9.50.2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8223. The VALIDATE statement is VALIDATE { identifier-1 } … (§2002:14.8.46.1, §2014:14.9.46.1, §2023:14.9.50.2), and
*> no ON OVERFLOW phrase follows it. The message calls the statement by its name in Table 12 (§2023:14.5.1), VALIDATE. The
*> control, a VALIDATE statement that ends after its operand, is SR-14_9_50_3-1.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8223A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(9) VALUE "12.5".
01 S PIC X(9).
PROCEDURE DIVISION.
MAIN-P.
    VALIDATE X ON OVERFLOW DISPLAY "OVERFLOW"
    STOP RUN.
