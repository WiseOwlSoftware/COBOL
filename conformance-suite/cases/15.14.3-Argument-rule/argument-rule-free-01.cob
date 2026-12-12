*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4712-byte-length-parenthesized-counter-register
*> rules: [AR-15.14.3-1]
*> portable: unverified
*>---
      *> PB4712 review R1-1 - the counter-register twin of the parenthesized function-identifier refusals. LINAGE-COUNTER written
      *> bare "references a temporary unsigned integer data item" (8.4.3.14.4 r1), so FUNCTION BYTE-LENGTH (15.14.3 r1, "a data item of any class or category") admits it (pb1153_counter_register_*).
      *> Enclosed in parentheses it is "an arithmetic expression enclosed in parentheses" (8.8.1.1), the same as (I2), which is
      *> refused: the expression binder drops the parentheses, and the argument screens read the bound tree, which is the register's.
      *> Expected: COBOL1627.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGBYTELENPARENCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb4712-counter.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F LINAGE IS 20 LINES.
       01 FR    PIC X(10).
       WORKING-STORAGE SECTION.
       01 I2    PIC S9(4) VALUE -7.
       01 X9    PIC X(9) VALUE "ABC".
       01 N     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION BYTE-LENGTH((LINAGE-COUNTER)).
           STOP RUN.
*>--- test
*> id: pb4712-byte-length-parenthesized-numeric-function
*> rules: [AR-15.14.3-1]
*> portable: unverified
*>---
      *> PB4712 - ISO §2023:15.14.3 AR1: "Argument-1 shall be an alphanumeric or national literal, a based entry, a type-name, or a data
      *> item of any class or category." FUNCTION ABS(I2) written bare is a function-identifier, which "references a temporary data
      *> item" (§2023:8.4.3.2.4 GR1), so BYTE-LENGTH(FUNCTION ABS(I2)) is legal (pb1398_length_of_function_result). Enclosed in
      *> parentheses it is "an arithmetic expression enclosed in parentheses" (§2023:8.8.1.1), as BYTE-LENGTH((I2)) is refused: the
      *> argument binder kept the call a function-identifier and BYTE-LENGTH((FUNCTION ABS(I2))) printed 0004.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGBYTELENPARENNUMFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I2    PIC S9(4) VALUE -7.
       01 N     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION BYTE-LENGTH((FUNCTION ABS(I2))).
           STOP RUN.
