*>--- conformance-case
*> id: pb9763_type_and_same_as_measured_by_a_constant_name_the_visible_item
*> rules: [GR-8.4.6.2.1-3, 2014-GR-8.4.5.1-3, 2002-GR-8.4.5.1-3]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9763 - §2023:8.4.6.2.1 GR3 (§2014:8.4.5.1 GR3, §2002:8.4.5.1 GR3) for the TYPE and SAME AS clauses of an entry that a constant's
*> LENGTH OF measures. PB9763TO declares the GLOBAL type TT, X(4), the GLOBAL group G of 9 characters and the GLOBAL item H, X(8).
*>   V TYPE TT is PB9763TI's own type TT, declared later (GR3 a)): [in], of 2 characters, and X(K1) VALUE "ab" is [ab].
*>   S SAME AS G is the container's G, which PB9763TI does not declare (GR3 b) 1.): LENGTH OF S is 9 and LENGTH OF M OF S is 5.
*>   W SAME AS H is PB9763TI's own H, declared later, of 3 characters.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763TO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TT IS TYPEDEF GLOBAL PIC X(4) VALUE "OUTR".
01 G IS GLOBAL.
   02 M PIC X(5).
   02 N PIC X(4).
01 H IS GLOBAL PIC X(8).
PROCEDURE DIVISION.
    CALL "PB9763TI"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763TI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 V TYPE TT.
01 K1 CONSTANT AS LENGTH OF V.
01 U PIC X(K1) VALUE "ab".
01 S SAME AS G.
01 K2 CONSTANT AS LENGTH OF S.
01 K3 CONSTANT AS LENGTH OF M OF S.
01 X1 PIC X(K2).
01 X2 PIC X(K3).
01 W SAME AS H.
01 K4 CONSTANT AS LENGTH OF W.
01 X3 PIC X(K4).
01 TT IS TYPEDEF PIC X(2) VALUE "in".
01 H PIC X(3).
PROCEDURE DIVISION.
    DISPLAY "[" V "][" U "] " FUNCTION LENGTH(X1) " " FUNCTION LENGTH(X2) " " FUNCTION LENGTH(X3)
    EXIT PROGRAM.
END PROGRAM PB9763TI.
END PROGRAM PB9763TO.
