*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: concat_below_2002
*> rules: [FMT-8.8.3.1]
*> portable: unverified
*>---
*> ISO 8.8.3: the concatenation expression (the & operator joining literals) is a COBOL-2002
*> introduction (concat-operator-2002; roadmap D6). Below 2002 the VersionConformancePass parse arm
*> rejects it on RECOGNITION with the 0900 introduction diagnostic (P10 Step 14 - the audit's
*> concat-at-85 witness).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGCBP10CC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(6).
PROCEDURE DIVISION.
MAIN.
    MOVE "ABC" & "DEF" TO W.
    DISPLAY W.
    STOP RUN.
*>--- test
*> id: concat_class_mismatch
*> rules: [SR-8.8.3.2-1]
*> portable: unverified
*>---
*> ISO 8.8.3.2 SR1: both operands of a concatenation expression shall be of the same class -
*> alphanumeric, boolean, or national. An alphanumeric literal & a national literal mix classes:
*> COBOL1540 (concat-class-mismatch, P10 Step 14) at every edition that has the operator.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGCMP10CC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(6).
PROCEDURE DIVISION.
MAIN.
    MOVE "AB" & N"CD" TO W.
    DISPLAY W.
    STOP RUN.
*>--- test
*> id: pb1406-concat-figurative-pair-class
*> rules: [SR-8.8.3.2-1, GR-8.8.3.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1406 - ISO 8.8.3.1 is {literal-1 | concatenation-
      *> expression-1} & literal-2, so SPACE & SPACE & N"AB" is
      *> (SPACE & SPACE) & N"AB". By 8.8.3.3 GR1b the inner expression
      *> is class alphanumeric, and it is a concatenation expression,
      *> not a figurative constant - so the outer pair is alphanumeric &
      *> national, which 8.8.3.2 SR1 forbids: COBOL1540. (Classing the
      *> chain by its first non-figurative operand accepted it.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG1406FPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC N(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE SPACE & SPACE & N"AB" TO W-N.
           DISPLAY W-N.
           STOP RUN.
*>--- test
*> id: pb5543-concat-national-symbolic-alphanumeric-pair
*> rules: [SR-8.8.3.2-1, GR-8.8.3.3-1]
*> portable: unverified
*>---
      *> kb/Work PB5543 - SYM-N is declared SYMBOLIC CHARACTERS FOR
      *> NATIONAL, so it is a national figurative constant (12.3.7.4
      *> GR11 c) and has no alphanumeric character value. In "X" &
      *> SYM-N the figurative takes the class of its partner, which is
      *> alphanumeric (8.8.3.3 GR1 a): the operands are not of the same
      *> class (8.8.3.2 SR1), COBOL1540. (The folder used to drop the
      *> national category and fold the pair as alphanumeric.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG5543NSA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS FOR NATIONAL SYM-N IS 67.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "X" & SYM-N TO W-X.
           DISPLAY W-X.
           STOP RUN.
*>--- test
*> id: pb1406_concat_word_operands
*> rules: [SR-8.8.3.2-1, GR-8.8.3.3-1, GR-8.8.3.3-2, FMT-8.8.3.1]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1406 - the operands of a concatenation expression
      *> (ISO 8.8.3.1: literal-1 & literal-2) include the two WORDS that
      *> stand for a literal, and its class is folded PAIRWISE (8.8.3.3
      *> GR1 a/b/c per (accumulated, next) pair). Expected values:
      *>   SYM-A / SYM-B = ordinals 66 / 67 of the native alphanumeric
      *>     set = "A" / "B" (12.3.7.4 GR11 b; ordinal n is code unit
      *>     n-1), each ONE character in a concatenation (8.3.3.6.4 GR3a)
      *>     and of its partner's class (8.8.3.3 GR1a)
      *>   V  = "V" & KA & K2 = "V" "Q" "QR" = VQQR, padded to X(6)
      *>     (13.10.3 SR2: a constant-name stands for its literal, also
      *>     inside another constant's literal-1)
      *>   "X" & SYM-A = XA ; SYM-A & "X" = AX
      *>   SYM-A & SYM-B & "!" = AB! (GR1b: SYM-A & SYM-B is class
      *>     alphanumeric, then GR1c with "!")
      *>   KN & N"Y" & SPACE = ZY + national space (GR1a: SPACE takes
      *>     class national)
      *>   B"0" & KB & ZERO = 010 (GR1c, then GR1a: ZERO is boolean 0)
      *>   WB = B"0" & KB & ZERO is a boolean relation (class boolean)
      *>   LENGTH(KA & "" & K2) = 3 (8.8.3.3 GR2)
      *>   "" & "" is a zero-length literal (GR2 second sentence), and
      *>     a zero-length sending item moved to X(4) fills it with
      *>     spaces (14.6.8.5 NOTE): [    ]
      *>   CLASS NHI FOR NATIONAL IS N"A" & HIGH-VALUE: inside SPECIAL-
      *>     NAMES the HIGH-VALUE of a NATIONAL clause is the highest
      *>     character of the NATIVE national sequence (12.3.7.4 GR10),
      *>     U+FFFF - so NX"FFFF" is in the class and NX"00FF" is not
      *>   CLASS NSP FOR NATIONAL IS SPACE & N"A": class national by
      *>     GR1a, so the national space is in the class
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1406CWORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-A SYM-B ARE 66 67
           CLASS NHI FOR NATIONAL IS N"A" & HIGH-VALUE
           CLASS NSP FOR NATIONAL IS SPACE & N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KA CONSTANT AS "Q".
       01 KN CONSTANT AS N"Z".
       01 KB CONSTANT AS B"1".
       01 K2 CONSTANT AS KA & "R".
       01 V PIC X(6) VALUE "V" & KA & K2.
       01 W PIC X(4).
       01 WN PIC N(3).
       01 WB PIC 1(3).
       01 N1 PIC N(1).
       01 L PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "V=[" V "]".
           MOVE "X" & SYM-A TO W.
           DISPLAY "W1=[" W "]".
           MOVE SYM-A & "X" TO W.
           DISPLAY "W2=[" W "]".
           MOVE SYM-A & SYM-B & "!" TO W.
           DISPLAY "W3=[" W "]".
           MOVE KN & N"Y" & SPACE TO WN.
           DISPLAY "N=[" WN "]".
           MOVE B"0" & KB & ZERO TO WB.
           DISPLAY "B=[" WB "]".
           IF WB = B"0" & KB & ZERO
               DISPLAY "BREL=EQ"
           ELSE
               DISPLAY "BREL=NE"
           END-IF.
           MOVE FUNCTION LENGTH(KA & "" & K2) TO L.
           DISPLAY "L=" L.
           MOVE "ABCD" TO W.
           MOVE "" & "" TO W.
           DISPLAY "Z=[" W "]".
           MOVE NX"FFFF" TO N1.
           IF N1 IS NHI DISPLAY "HI=IN" ELSE DISPLAY "HI=OUT" END-IF.
           MOVE NX"00FF" TO N1.
           IF N1 IS NHI DISPLAY "FF=IN" ELSE DISPLAY "FF=OUT" END-IF.
           MOVE N" " TO N1.
           IF N1 IS NSP DISPLAY "SP=IN" ELSE DISPLAY "SP=OUT" END-IF.
           GOBACK.
END PROGRAM PB1406CWORD.
