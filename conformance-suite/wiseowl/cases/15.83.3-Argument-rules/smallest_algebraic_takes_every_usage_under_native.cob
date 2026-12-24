*>--- conformance-case
*> id: smallest_algebraic_takes_every_usage_under_native
*> rules: [AR-15.83.3-4, DOC-A.1-180]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:15.83.3 AR4: "If native arithmetic is in effect, the usage
*> restrictions for argument-1 shall be implementor-defined." WiseOwl
*> COBOL has none beyond the class of the argument (DOC-A.1-180): each
*> numeric usage is taken. The program states no ARITHMETIC clause, so
*> native arithmetic is in effect.
*> The value of a fixed-point item is one unit of its last digit. That
*> of a floating-point item is the smallest positive value of its form:
*> 2 to the power -149 for 32 bits and 2 to the power -1074 for 64
*> bits.
*> Fails if a usage is refused, or if the value is that of another
*> form.
IDENTIFICATION DIVISION.
PROGRAM-ID. SMLALG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A1 PIC S999.
01 A2 PIC 99V9(3) USAGE BINARY.
01 A3 PIC S9PP USAGE PACKED-DECIMAL.
01 A4 USAGE BINARY-CHAR.
01 A5 PIC 9V99 USAGE NATIONAL.
01 A6 USAGE BINARY-DOUBLE UNSIGNED.
01 A7 PIC S9(4)V9 COMP-5.
01 F1 USAGE FLOAT-SHORT.
01 F2 USAGE FLOAT-LONG.
01 F3 USAGE FLOAT-EXTENDED.
01 F4 USAGE FLOAT-BINARY-32.
01 F5 USAGE FLOAT-BINARY-64.
01 E PIC -(5)9.999.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION SMALLEST-ALGEBRAIC(A1)
    DISPLAY "DISPLAY        " E
    COMPUTE E = FUNCTION SMALLEST-ALGEBRAIC(A2)
    DISPLAY "BINARY         " E
    COMPUTE E = FUNCTION SMALLEST-ALGEBRAIC(A3)
    DISPLAY "PACKED-DECIMAL " E
    COMPUTE E = FUNCTION SMALLEST-ALGEBRAIC(A4)
    DISPLAY "BINARY-CHAR    " E
    COMPUTE E = FUNCTION SMALLEST-ALGEBRAIC(A5)
    DISPLAY "NATIONAL       " E
    COMPUTE E = FUNCTION SMALLEST-ALGEBRAIC(A6)
    DISPLAY "BINARY-DOUBLE  " E
    COMPUTE E = FUNCTION SMALLEST-ALGEBRAIC(A7)
    DISPLAY "COMP-5         " E
    DISPLAY "FLOAT-SHORT     " FUNCTION SMALLEST-ALGEBRAIC(F1)
    DISPLAY "FLOAT-LONG      " FUNCTION SMALLEST-ALGEBRAIC(F2)
    DISPLAY "FLOAT-EXTENDED  " FUNCTION SMALLEST-ALGEBRAIC(F3)
    DISPLAY "FLOAT-BINARY-32 " FUNCTION SMALLEST-ALGEBRAIC(F4)
    DISPLAY "FLOAT-BINARY-64 " FUNCTION SMALLEST-ALGEBRAIC(F5)
    STOP RUN.
