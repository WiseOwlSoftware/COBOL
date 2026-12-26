*>--- conformance-case
*> id: scr-legal-cursor-and-crt-status-in-a-program
*> rules: [2002-SR-12.2.6.2-1, 2014-SR-12.3.6.2-1, SR-12.3.7.3-1, 2002-SR-12.2.6.2-4, 2014-SR-12.3.6.2-4,
*>    SR-12.3.7.3-4]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:12.2.6.2 SR1: "At the outer level of a source unit that defines a class, the CURSOR and CRT STATUS clauses
*> shall not be specified." The legal side: each clause stands at the outer level of a source unit that defines a
*> program. §2002:12.2.6.2 SR4 asks for the GLOBAL clause "if the program definition contains one or more program
*> definitions": neither program contains one, and neither item has the clause. A compiler that refuses the clauses in
*> a program, or asks for GLOBAL in every program, does not translate them. Each program has one of the two clauses,
*> because the format of 2002 prints them in one sequence and the later formats in the other. The later texts have the
*> same rules: §2014:12.3.6.2 SR1 and SR4, §2023:12.3.7.3 SR1 and SR4.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGPRGA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS CUR-POS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CUR-POS PIC 9(6) VALUE 1001.
01  CUR-TXT PIC X(6).
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE CUR-POS TO CUR-TXT
    DISPLAY "CURSOR ITEM " CUR-TXT
    CALL "SLGPRGB"
    STOP RUN.
END PROGRAM SLGPRGA.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGPRGB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS CRT-ST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CRT-ST PIC X(4) VALUE "ABCD".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "CRT STATUS ITEM " CRT-ST
    GOBACK.
END PROGRAM SLGPRGB.
