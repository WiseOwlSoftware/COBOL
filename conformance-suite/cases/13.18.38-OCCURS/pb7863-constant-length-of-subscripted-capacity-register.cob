*>--- conformance-case
*> id: pb7863-constant-length-of-subscripted-capacity-register
*> rules: [SR-13.18.38.3-31, 2014-SR-13.18.38.2-31]
*> source-format: free
*>---
*> "Data-name-3 shall not be subscripted" (§2023:13.18.38.3 SR31; §2014:13.18.38.2 SR31), in a constant entry's length phrase as in a
*> statement. The control is pb7863_constant_length_of_capacity_register, which writes the name alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7863S.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP-T FROM 2 TO 9.
01 K CONSTANT AS LENGTH OF CAP-T (1).
PROCEDURE DIVISION.
MAIN-P.
    CONTINUE
    STOP RUN.
END PROGRAM PB7863S.
