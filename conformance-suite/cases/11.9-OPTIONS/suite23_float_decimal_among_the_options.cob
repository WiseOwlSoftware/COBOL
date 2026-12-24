*>--- conformance-case
*> id: suite23_float_decimal_among_the_options
*> rules: [FMT-11.9.2]
*> accept: {from: 2023}
*> requires: [A.3-9, A.3-10, A.3-12, A.3-13]
*> source-format: free
*> portable: unverified
*>---
*> §2023:11.9.2, the general format of the OPTIONS paragraph: "OPTIONS. [ arithmetic-clause ] [ default-rounded-clause ] [
*> entry-convention-clause ] [ float-binary-clause ] [ float-decimal-clause ] [ initialize-clause ] [
*> intermediate-rounding-clause ] [.]"
*> The seven clauses together; the six without FLOAT-DECIMAL are the test suite23_every_options_clause.
*> S23OPDA writes the seven clauses in the order of the format. S23OPDB writes none, and then the last period may be omitted
*> too (§2023:11.9.3 SR1). S23OPDC writes the second and the sixth clause only, so each clause is optional.
*>   DEFAULT ROUNDED MODE IS TRUNCATION: 1.5 ROUNDED into one digit is 1 (§2023:11.9.6); without a clause it is 2.
*>   INITIALIZE WORKING-STORAGE TO SPACES: the item without a VALUE clause has spaces from the start (§2023:11.9.10.4 GR4,
*>   GR5 e). It is shown by a contained program that receives it by reference.
*> The other clauses choose native arithmetic, the COBOL convention and forms of floating-point items that the programs
*> do not have; they change nothing here.
*> Fails if one of the clauses is refused in its place, if a clause is not optional, or if DEFAULT ROUNDED or INITIALIZE has no
*> effect beside the others.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23OPDA.
OPTIONS.
    ARITHMETIC IS NATIVE
    DEFAULT ROUNDED MODE IS TRUNCATION
    ENTRY-CONVENTION IS COBOL
    FLOAT-BINARY DEFAULT IS HIGH-ORDER-LEFT
    FLOAT-DECIMAL DEFAULT IS HIGH-ORDER-LEFT BINARY-ENCODING
    INITIALIZE WORKING-STORAGE SECTION TO SPACES
    INTERMEDIATE ROUNDING IS NEAREST-EVEN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9V9 VALUE 1.5.
01 R-E PIC 9B.
01 W PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE R-E ROUNDED = A
    DISPLAY "ALL SEVEN " R-E
    CALL "S23OPDS" USING W
    CALL "S23OPDB"
    CALL "S23OPDC"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23OPDS.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(3).
PROCEDURE DIVISION USING L.
SUB-P.
    DISPLAY "(" L ")"
    GOBACK.
END PROGRAM S23OPDS.
END PROGRAM S23OPDA.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23OPDB.
OPTIONS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9V9 VALUE 1.5.
01 R-E PIC 9B.
PROCEDURE DIVISION.
SUB-P.
    COMPUTE R-E ROUNDED = A
    DISPLAY "NONE " R-E
    GOBACK.
END PROGRAM S23OPDB.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23OPDC.
OPTIONS.
    DEFAULT ROUNDED MODE IS TRUNCATION
    INITIALIZE ALL TO SPACES
    .
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9V9 VALUE 1.5.
01 R-E PIC 9B.
01 W PIC X(3).
PROCEDURE DIVISION.
SUB-P.
    COMPUTE R-E ROUNDED = A
    DISPLAY "TWO " R-E
    CALL "S23OPDT" USING W
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23OPDT.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(3).
PROCEDURE DIVISION USING L.
SUB-P.
    DISPLAY "(" L ")"
    GOBACK.
END PROGRAM S23OPDT.
END PROGRAM S23OPDC.
