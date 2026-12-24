*>--- conformance-case
*> id: 2002-GR-C_2_1-T1_1
*> rules: [2002-GR-C.2.1-T1.1, 2014-GR-B.3.1-T1.1]
*> accept: [2002, 2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:C.2.1 Table 1 row 1: "Latin: | 0041-005A, 0061-007A, 00AA, 00BA, 00C0-00D6, 00D8-00F6, 00F8-01F5, 01FA-0217,
*> 0250-02A8, 1E00-1E9B, 1EA0-1EF9, 207F" The row lists the letters of the Latin script that a user-defined word may
*> have. The test uses the basic letters alone, which every COBOL character set has: each of the 26 is in two words,
*> written in lowercase in one place and in uppercase in the other, and each word keeps its own item. A compiler that
*> refuses a letter in a word, or that takes a lowercase letter as another letter than its uppercase one, does not
*> compile the program, or a position holds another letter. The extended letters of the row are not used:
*> 2002-GR-C_2_1-T1_1-2 has some of them.
IDENTIFICATION DIVISION.
PROGRAM-ID. LETTERS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  waa   PIC X VALUE "A".
01  X-AA2 PIC X VALUE "a".
01  wbb   PIC X VALUE "B".
01  X-BB2 PIC X VALUE "b".
01  wcc   PIC X VALUE "C".
01  X-CC2 PIC X VALUE "c".
01  wdd   PIC X VALUE "D".
01  X-DD2 PIC X VALUE "d".
01  wee   PIC X VALUE "E".
01  X-EE2 PIC X VALUE "e".
01  wff   PIC X VALUE "F".
01  X-FF2 PIC X VALUE "f".
01  wgg   PIC X VALUE "G".
01  X-GG2 PIC X VALUE "g".
01  whh   PIC X VALUE "H".
01  X-HH2 PIC X VALUE "h".
01  wii   PIC X VALUE "I".
01  X-II2 PIC X VALUE "i".
01  wjj   PIC X VALUE "J".
01  X-JJ2 PIC X VALUE "j".
01  wkk   PIC X VALUE "K".
01  X-KK2 PIC X VALUE "k".
01  wll   PIC X VALUE "L".
01  X-LL2 PIC X VALUE "l".
01  wmm   PIC X VALUE "M".
01  X-MM2 PIC X VALUE "m".
01  wnn   PIC X VALUE "N".
01  X-NN2 PIC X VALUE "n".
01  woo   PIC X VALUE "O".
01  X-OO2 PIC X VALUE "o".
01  wpp   PIC X VALUE "P".
01  X-PP2 PIC X VALUE "p".
01  wqq   PIC X VALUE "Q".
01  X-QQ2 PIC X VALUE "q".
01  wrr   PIC X VALUE "R".
01  X-RR2 PIC X VALUE "r".
01  wss   PIC X VALUE "S".
01  X-SS2 PIC X VALUE "s".
01  wtt   PIC X VALUE "T".
01  X-TT2 PIC X VALUE "t".
01  wuu   PIC X VALUE "U".
01  X-UU2 PIC X VALUE "u".
01  wvv   PIC X VALUE "V".
01  X-VV2 PIC X VALUE "v".
01  www   PIC X VALUE "W".
01  X-WW2 PIC X VALUE "w".
01  wxx   PIC X VALUE "X".
01  X-XX2 PIC X VALUE "x".
01  wyy   PIC X VALUE "Y".
01  X-YY2 PIC X VALUE "y".
01  wzz   PIC X VALUE "Z".
01  X-ZZ2 PIC X VALUE "z".
01  RES PIC X(26).
01  RES2 PIC X(26).
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE WAA TO RES (1:1)
    MOVE x-aa2 TO RES2 (1:1)
    MOVE WBB TO RES (2:1)
    MOVE x-bb2 TO RES2 (2:1)
    MOVE WCC TO RES (3:1)
    MOVE x-cc2 TO RES2 (3:1)
    MOVE WDD TO RES (4:1)
    MOVE x-dd2 TO RES2 (4:1)
    MOVE WEE TO RES (5:1)
    MOVE x-ee2 TO RES2 (5:1)
    MOVE WFF TO RES (6:1)
    MOVE x-ff2 TO RES2 (6:1)
    MOVE WGG TO RES (7:1)
    MOVE x-gg2 TO RES2 (7:1)
    MOVE WHH TO RES (8:1)
    MOVE x-hh2 TO RES2 (8:1)
    MOVE WII TO RES (9:1)
    MOVE x-ii2 TO RES2 (9:1)
    MOVE WJJ TO RES (10:1)
    MOVE x-jj2 TO RES2 (10:1)
    MOVE WKK TO RES (11:1)
    MOVE x-kk2 TO RES2 (11:1)
    MOVE WLL TO RES (12:1)
    MOVE x-ll2 TO RES2 (12:1)
    MOVE WMM TO RES (13:1)
    MOVE x-mm2 TO RES2 (13:1)
    MOVE WNN TO RES (14:1)
    MOVE x-nn2 TO RES2 (14:1)
    MOVE WOO TO RES (15:1)
    MOVE x-oo2 TO RES2 (15:1)
    MOVE WPP TO RES (16:1)
    MOVE x-pp2 TO RES2 (16:1)
    MOVE WQQ TO RES (17:1)
    MOVE x-qq2 TO RES2 (17:1)
    MOVE WRR TO RES (18:1)
    MOVE x-rr2 TO RES2 (18:1)
    MOVE WSS TO RES (19:1)
    MOVE x-ss2 TO RES2 (19:1)
    MOVE WTT TO RES (20:1)
    MOVE x-tt2 TO RES2 (20:1)
    MOVE WUU TO RES (21:1)
    MOVE x-uu2 TO RES2 (21:1)
    MOVE WVV TO RES (22:1)
    MOVE x-vv2 TO RES2 (22:1)
    MOVE WWW TO RES (23:1)
    MOVE x-ww2 TO RES2 (23:1)
    MOVE WXX TO RES (24:1)
    MOVE x-xx2 TO RES2 (24:1)
    MOVE WYY TO RES (25:1)
    MOVE x-yy2 TO RES2 (25:1)
    MOVE WZZ TO RES (26:1)
    MOVE x-zz2 TO RES2 (26:1)
    DISPLAY "[" RES "]"
    DISPLAY "[" RES2 "]"
    STOP RUN.
