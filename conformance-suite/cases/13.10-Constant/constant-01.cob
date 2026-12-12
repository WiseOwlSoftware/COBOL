      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c05_constant_expr_truncated_integer
      *> rules: [GR-13.10.4-3, GR-13.10.4-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:13.10.4 GR4 — a constant AS arithmetic-expression is
      *>   truncated to an integer
      *> Rule: "If arithmetic-expression-1 is specified, it is evaluated
      *>   in accordance with 7.3.6, Compile-time arithmetic
      *>   expressions, to determine the value of constant-name-1. The
      *>   class and category of constant-name-1 is numeric.
      *>   Constant-name-1 is an integer."
      *> cite.py --check 13.10.4 "If arithmetic-expression-1 is
      *>   specified, it is evaluated in accordance with 7.3.6" -> OK
      *>   §2023:13.10.4 GR4  (General rules)
      *> cite.py --check 7.3.6.3 "The final result of the arithmetic
      *>   expression shall be truncated to the integer part of the
      *>   value" -> OK  §2023:7.3.6.3 GR3  (General rules)
      *> cite.py --check 13.10.3 "If the operand of the constant entry
      *>   consists of a single numeric literal, that operand is treated
      *>   as a literal, not as an arithmetic-expression" -> OK
      *>   §2023:13.10.3 SR1  (Syntax rules)
      *> cite.py --check 13.10.3 "If constant-name-1 is an integer, it
      *>   may also be used to specify repetition in a picture
      *>   character-string" -> OK  §2023:13.10.3 SR2  (Syntax rules)
      *> §2023:15.49.4: INTEGER-PART = SIGN(a) * INTEGER(ABS(a)), i.e.
      *>   truncation TOWARD ZERO.
      *> Derivation (W-E is PIC -9.9, so a surviving fraction shows):
      *>   K-HALF = 7 / 2 = 3.5 -> 3                     -> "HALF= 3.0"
      *>   K-NEG = -7 / 2 = -3.5 -> -3 (toward zero, not -4) ->
      *>     "NEG=-3.0"
      *>   K-SUM = 0.5 + 0.6 = 1.1 -> 1                  -> "SUM= 1.0"
      *>   K-MUL = 0.4 * 2 = 0.8 -> 0 (truncated, not rounded) ->
      *>     "MUL= 0.0"
      *>   K-LIT = 0.5 is a single literal (SR1), kept  -> "LIT= 0.5"
      *>   K-HALF is an integer: PIC X(K-HALF) is X(3), so "ABCDE" ->
      *>     "[ABC]"
      *>   OCCURS K-HALF: 3 entries of PIC X(2), LENGTH 6 -> "TABLEN=06"
      *>   numeric: 10 * K-HALF + K-NEG = 30 - 3 = 27    -> "ARITH=27"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K-HALF CONSTANT AS 7 / 2.
       01 K-NEG  CONSTANT AS -7 / 2.
       01 K-SUM  CONSTANT AS 0.5 + 0.6.
       01 K-MUL  CONSTANT AS 0.4 * 2.
       01 K-LIT  CONSTANT AS 0.5.
       01 W-E    PIC -9.9.
       01 W-TXT  PIC X(K-HALF).
       01 W-TAB.
          05 W-ENT PIC X(2) OCCURS K-HALF.
       01 W-LEN  PIC 99.
       01 W-N    PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE K-HALF TO W-E.
           DISPLAY "HALF=" W-E.
           MOVE K-NEG TO W-E.
           DISPLAY "NEG=" W-E.
           MOVE K-SUM TO W-E.
           DISPLAY "SUM=" W-E.
           MOVE K-MUL TO W-E.
           DISPLAY "MUL=" W-E.
           MOVE K-LIT TO W-E.
           DISPLAY "LIT=" W-E.
           MOVE "ABCDE" TO W-TXT.
           DISPLAY "[" W-TXT "]".
           MOVE FUNCTION LENGTH(W-TAB) TO W-LEN.
           DISPLAY "TABLEN=" W-LEN.
           COMPUTE W-N = 10 * K-HALF + K-NEG.
           DISPLAY "ARITH=" W-N.
           GOBACK.
       END PROGRAM L1C05A.
      *>--- test
      *> id: pb6450-constant-word-repetition-at-85
      *> rules: [SR-13.10.3-2]
      *>---
      *> kb/Work PB6450 - the refusal below the introducing edition of pb6450_constant_word_repetition.
      *> COBOL-85 has no constant entry (it is COBOL-2002's, §2002:13.9), so a PICTURE repetition
      *> by constant-name is refused at 85 with the constant entry it needs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6450R85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 2ND-LEN CONSTANT AS 3.
       01 F2 PIC X(2ND-LEN) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "UNREACHED"
           STOP RUN.
      *>--- test
      *> id: pb6450_constant_word_repetition
      *> rules: [SR-13.10.3-2]
      *> accept: [2002]
      *>---
      *> kb/Work PB6450 - a PICTURE repetition position names an integer constant-name whatever COBOL
      *> word spells it. §2023:13.10.3 SR2: "If constant-name-1 is an integer, it may also be used to
      *> specify repetition in a picture character-string". The constant-name is a user-defined word:
      *> §2023:8.3.2.1 admits basic letters, basic digits, hyphen and underscore ("The hyphen or underscore
      *> shall not appear as the first or last character"), and §2023:8.3.2.2 asks only that "each
      *> user-defined word shall contain at least one basic letter or extended letter", so a word may
      *> hold an underscore (MAX_LEN) and may begin with a digit (2ND-LEN).
      *> Expected values (13.10.4 GR1, the constant stands for its literal):
      *>   F1 is X(MAX_LEN) = X(5): VALUE "ABCDE" fits, length 5
      *>   F2 is X(2ND-LEN) = X(3): VALUE "ABC" fits, length 3
      *> Each leg fails if the repetition word is not substituted: the PICTURE is then malformed and the
      *> program is refused, or the item is one position long and the lengths differ.
      *> The refusal below the introducing edition: pb6450-constant-word-repetition-at-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6450REP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MAX_LEN CONSTANT AS 5.
       01 2ND-LEN CONSTANT AS 3.
       01 F1 PIC X(MAX_LEN) VALUE "ABCDE".
       01 F2 PIC X(2ND-LEN) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION LENGTH (F1) = 5 AND F1 = "ABCDE"
               DISPLAY "F1 X(MAX_LEN) IS X(5)"
           ELSE
               DISPLAY "F1 WRONG"
           END-IF
           IF FUNCTION LENGTH (F2) = 3 AND F2 = "ABC"
               DISPLAY "F2 X(2ND-LEN) IS X(3)"
           ELSE
               DISPLAY "F2 WRONG"
           END-IF
           GOBACK.
       END PROGRAM PB6450REP.
      *>--- test
      *> id: pb780_constant_name_options_fill
      *> rules: [SR-13.10.3-2]
      *> accept: [2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB780 - literal-1 of the OPTIONS INITIALIZE clause
      *>   written as a constant-name, in every source element that
      *>   carries an OPTIONS paragraph.
      *> 13.10.3 SR2: "constant-name-1 may be used anywhere that a
      *>   format specifies a literal of the class and category of
      *>   constant-name-1"; 11.9.10.2 prints literal-1 in the clause.
      *> 13.10.4 GR1: the effect is "as if literal-1 ... were written
      *>   where constant-name-1 is written", so 11.9.10.3 SR1 (a
      *>   one-byte hexadecimal-alphanumeric literal) holds for each
      *>   constant below, written X"nn".
      *> 11.9.10.4 GR5 c) fills with literal-1's byte; no rule makes a
      *>   constant-name defined later in the element unusable here.
      *> Derivation (VALUE-less alphanumeric items):
      *>   S=[FFF]  PB780OF's WORKING-STORAGE, filled with KF = X"46",
      *>            an entry written after the OPTIONS paragraph.
      *>   T=[GG]   contained PB780OI fills with its container's GLOBAL
      *>            constant KG = X"47" (8.4.6.2.2 scope).
      *>   FW=[XX]  the FACTORY paragraph's own constant KX = X"58".
      *>   OW=[OOO] the OBJECT paragraph's own constant KO = X"4F".
      *>   M1=[MMM] method M1's LOCAL-STORAGE, its own constant KM.
      *>   M2=[OOO] method M2 names its object's constant KO.
      *>   U=[JJ]   contained PB780OJ fills with KK, written AS KJ, that
      *>            is AS X"4A": KK is as if X"4A" were written
      *>            (13.10.4 GR1), so SR1 holds of the literal KJ
      *>            stands for, never of the word KJ (review R1-1).
      *>   V=[HHHH] contained PB780OK fills with KH, FROM compilation
      *>            variable PB780VH defined AS X"48": GR1, "as if
      *>            ... the text represented by compilation-variable-
      *>            name-1 were written", and 7.3.11.1 names it "a
      *>            particular literal value".
       >>DEFINE PB780VH AS X"48"
       IDENTIFICATION DIVISION.
       CLASS-ID. PB780OC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       OPTIONS.
           INITIALIZE WORKING-STORAGE TO KX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FW PIC X(2).
       01 KX CONSTANT AS X"58".
       PROCEDURE DIVISION.
       METHOD-ID. FM.
       PROCEDURE DIVISION.
           DISPLAY "FW=[" FW "]".
       END METHOD FM.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       OPTIONS.
           INITIALIZE WORKING-STORAGE TO KO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OW PIC X(3).
       01 KO CONSTANT AS X"4F".
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       OPTIONS.
           INITIALIZE LOCAL-STORAGE TO KM.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 F PIC X(3).
       01 KM CONSTANT AS X"4D".
       PROCEDURE DIVISION.
           DISPLAY "OW=[" OW "] M1=[" F "]".
       END METHOD M1.
       METHOD-ID. M2.
       OPTIONS.
           INITIALIZE LOCAL-STORAGE TO KO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 F PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "M2=[" F "]".
       END METHOD M2.
       END OBJECT.
       END CLASS PB780OC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780OF.
       OPTIONS.
           INITIALIZE WORKING-STORAGE SECTION TO KF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB780OC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(3).
       01 KF CONSTANT AS X"46".
       01 KG CONSTANT GLOBAL AS X"47".
       01 O1 USAGE OBJECT REFERENCE PB780OC.
       PROCEDURE DIVISION.
           DISPLAY "S=[" S "]"
           CALL "PB780OI"
           CALL "PB780OJ"
           CALL "PB780OK"
           INVOKE PB780OC "FM"
           INVOKE PB780OC "NEW" RETURNING O1
           INVOKE O1 "M1"
           INVOKE O1 "M2"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780OI.
       OPTIONS.
           INITIALIZE WORKING-STORAGE TO KG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY "T=[" T "]"
           GOBACK.
       END PROGRAM PB780OI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780OJ.
       OPTIONS.
           INITIALIZE WORKING-STORAGE TO KK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U PIC X(2).
       01 KJ CONSTANT AS X"4A".
       01 KK CONSTANT AS KJ.
       PROCEDURE DIVISION.
           DISPLAY "U=[" U "]"
           GOBACK.
       END PROGRAM PB780OJ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780OK.
       OPTIONS.
           INITIALIZE WORKING-STORAGE TO KH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4).
       01 KH CONSTANT FROM PB780VH.
       PROCEDURE DIVISION.
           DISPLAY "V=[" V "]"
           GOBACK.
       END PROGRAM PB780OK.
       END PROGRAM PB780OF.
