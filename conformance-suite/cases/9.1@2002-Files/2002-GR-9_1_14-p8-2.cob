*>--- conformance-case
*> id: 2002-GR-9_1_14-p8-2
*> rules: [2002-GR-9.1.14-p8, 2014-GR-9.1.14-p1, GR-9.1.15-p8, 2014-GR-9.1.14-p8,
*>    2002-GR-9.1.14-p1]
*> accept: {from: 2002}
*> requires: [A.4.7]
*> source-format: free
*>---
*> §2002:9.1.14 p8: "The setting of a file lock is part of the atomic operation of an I-O statement." The lock is there
*> when a successful OPEN completes: the second connector is refused with status 61, a non-fatal condition, so the
*> program needs no declarative. The refused OPEN has set no lock, or the first connector could not open the file again,
*> and CLOSE gives the lock up. A compiler that sets the lock with the first READ or WRITE, or that leaves one behind
*> after a refused OPEN, prints another status. §2023:9.1.15 p8 says it so: "The successful opening of a file
*> establishes a file lock for the applicable sharing rules, thereby preventing other run units from opening that file
*> with incompatible sharing rules."
*> The later text has the same rule: §2014:9.1.14 p8.
IDENTIFICATION DIVISION.
PROGRAM-ID. LKATOM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT A ASSIGN TO "LKATOM.DAT"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS SA.
    SELECT B ASSIGN TO "LKATOM.DAT"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS SB.
DATA DIVISION.
FILE SECTION.
FD  A.
01  AR PIC X(4).
FD  B.
01  BR PIC X(4).
WORKING-STORAGE SECTION.
01  SA PIC XX.
01  SB PIC XX.
PROCEDURE DIVISION.
MAIN-PARA.
*>  A successful OPEN has set the lock when it completes.
    OPEN OUTPUT SHARING WITH NO OTHER B
    DISPLAY "B CREATES " SB
    OPEN INPUT SHARING WITH NO OTHER A
    DISPLAY "A WHILE B IS OPEN " SA
    MOVE "DATA" TO BR
    WRITE BR
    CLOSE B
*>  The unsuccessful OPEN of A has set none.
    OPEN INPUT SHARING WITH NO OTHER B
    DISPLAY "B AFTER THE REFUSED A " SB
    OPEN INPUT SHARING WITH NO OTHER A
    DISPLAY "A WHILE B IS OPEN " SA
*>  The CLOSE gives the lock up.
    CLOSE B
    OPEN INPUT SHARING WITH NO OTHER A
    DISPLAY "A AFTER THE CLOSE OF B " SA
    CLOSE A
    STOP RUN.
