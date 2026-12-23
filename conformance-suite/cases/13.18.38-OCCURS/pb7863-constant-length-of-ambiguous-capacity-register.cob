*>--- conformance-case
*> id: pb7863-constant-length-of-ambiguous-capacity-register
*> rules: [GR-13.18.38.4-15, 2014-GR-13.18.38.3-15]
*> source-format: free
*>---
*> Data-name-3 of a table that two TYPE clauses copy is defined in each copy, and "if qualifiers are required for uniqueness, it
*> shall be treated as though implicitly defined at the same level as the entry containing the OCCURS clause" (§2023:13.18.38.3
*> SR30; §2014:13.18.38.2 SR30): CAP-C alone names both.
*> The control is the TYPED leg of pb7863_constant_length_of_capacity_register, which writes CAP-C OF W.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7863A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TT TYPEDEF.
   05 C PIC X(3) OCCURS DYNAMIC CAPACITY IN CAP-C FROM 1 TO 3.
01 V TYPE TT.
01 W TYPE TT.
01 K-TYPED CONSTANT AS LENGTH OF CAP-C.
PROCEDURE DIVISION.
MAIN-P.
    CONTINUE
    STOP RUN.
END PROGRAM PB7863A.
