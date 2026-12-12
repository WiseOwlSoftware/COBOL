*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1947-report-line-constant-noninteger
*> rules: [SR-13.10.3-2]
*> portable: unverified
*>---
*> kb/Work PB1947 - ISO 13.10.3 SR2: constant-name-1 may be used "anywhere that a format specifies a literal
*>   of the class and category of constant-name-1", and the LINE clause's integer-2 is an integer literal
*>   position (5.5 1)), so only an INTEGER constant-name may stand there. KA is alphanumeric.
*>   cite.py: OK  13.10.3 2)  (Syntax rules)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1947N3.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB1947N3.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  KA CONSTANT AS "AB".
REPORT SECTION.
RD  R PAGE LIMIT IS 20 LINES.
01  D1 TYPE DE LINE PLUS KA.
    03  COLUMN 1 PIC X(2) VALUE "AB".
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb1947_report_constant_operands
*> rules: [SR-13.10.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1947 - ISO 13.10.3 SR2: "Except in a compiler directive, constant-name-1 may be used
      *>   anywhere that a format specifies a literal of the class and category of constant-name-1."
      *>   cite.py: OK  13.10.3 2)  (Syntax rules)
      *> 5.5 1): an integer-n "refers to a fixed-point integer literal", so every integer-n of a general
      *>   format is a literal position and an integer constant-name stands there.
      *>   cite.py: OK  5.5 1)  (Integer operands)
      *> 13.10.4 GR1: the effect of constant-name-1 is "as if literal-1 ... were written where
      *>   constant-name-1 is written."
      *>   cite.py: OK  13.10.4 1)  (General rules)
      *> The report grammar spelled each integer position of the PAGE, LINE, COLUMN and NEXT GROUP
      *> clauses and of OCCURS ... STEP as a bare integer literal, so every constant-name below was
      *> COBOL0309 "A literal value is expected here, not a data-name".
      *>
      *> DERIVATION. Constants: KP 12 (page limit), KW 40 (page width), KH 2 (HEADING), KF 3 (FIRST
      *> DETAIL), KD 9 (LAST DETAIL), KT 11 (FOOTING), KC 5 (COLUMN), KR 3 (COLUMN PLUS), KL 2 (LINE
      *> PLUS), KA 4 (absolute LINE), KG 1 (NEXT GROUP PLUS), KN 2 (OCCURS), KS 6 (STEP).
      *> The PAGE clause is therefore PAGE LIMIT 12 LINES 40 COLUMNS HEADING 2 FIRST DETAIL 3 LAST
      *> DETAIL 9 FOOTING 11 (13.18.39.2); no page heading or footing group is described.
      *>   13.18.39.4 GR2 a): "Integer-1 is the page limit."
      *>   cite.py: OK  13.18.39.4 2) a)  (General rules)
      *> Line 3 - D1 is the first body group of the page and its first LINE clause is relative, so
      *> 13.18.35.4 GR5 b) 3. puts it on the FIRST DETAIL line (3), ignoring integer-2. COLUMN 5 puts the
      *> PIC 9 "5" at column 5; 13.18.14.4 GR9 leaves the horizontal counter at 5, and COLUMN PLUS 3 puts
      *> the next item's leftmost column at 5 + 3 = 8 (GR8: "The position of the item's leftmost character
      *> is obtained by adding integer-2 to the current line's horizontal counter."): "AB" at columns 8-9,
      *> so the line is four spaces, 5, two spaces, AB.
      *> Line 4 - D2's first LINE clause is absolute (4) and 4 > LINE-COUNTER (3), so the page fit is
      *> successful (13.18.35.4 GR4 b) and the line is printed on line 4 (GR5 a): "ZZ" at column 1. Its NEXT
      *> GROUP PLUS 1 adds 1 to LINE-COUNTER, because 1 + 4 < the FOOTING integer 11 (13.18.37.4 GR4 b):
      *> LINE-COUNTER becomes 5.
      *> Line 7 - D3's LINE PLUS 2 is relative, not the first body group on the page, so its line is
      *> LINE-COUNTER + 2 = 7 (13.18.35.4 GR5 b) 3.), which also fits (trial sum 7 <= LAST DETAIL 9). Its
      *> entry OCCURS 2 TIMES STEP 6 with COLUMN 1 and VALUE 7 prints 7 at columns 1 and 7
      *> (13.18.38.4 GR12 a); 13.18.63.4 GR9 via GR21). Lines 5 and 6 are unoccupied, hence blank (GR7).
      *>   (Without the NEXT GROUP clause D3 would be on line 6, which is what tells the clause was read.)
      *> The read-back numbers each physical line and prints its first 12 bytes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1947CON.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1947CON.TXT".
           SELECT CHK ASSIGN TO "PB1947CON.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  KP CONSTANT AS 12.
       01  KW CONSTANT AS 40.
       01  KH CONSTANT AS 2.
       01  KF CONSTANT AS 3.
       01  KD CONSTANT AS 9.
       01  KT CONSTANT AS 11.
       01  KC CONSTANT AS 5.
       01  KR CONSTANT AS 3.
       01  KL CONSTANT AS 2.
       01  KA CONSTANT AS 4.
       01  KG CONSTANT AS 1.
       01  KN CONSTANT AS 2.
       01  KS CONSTANT AS 6.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R PAGE LIMIT IS KP LINES KW COLUMNS HEADING KH
           FIRST DETAIL KF LAST DETAIL KD FOOTING KT.
       01  D1 TYPE DE LINE PLUS KL.
           03  COLUMN KC PIC 9 VALUE KC.
           03  COLUMN PLUS KR PIC X(2) VALUE "AB".
       01  D2 TYPE DE LINE KA NEXT GROUP PLUS KG.
           03  COLUMN 1 PIC X(2) VALUE "ZZ".
       01  D3 TYPE DE LINE PLUS KL.
           03  COLUMN 1 PIC 9 OCCURS KN TIMES STEP KS VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE D1.
           GENERATE D2.
           GENERATE D3.
           TERMINATE R.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = X"0A"
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = X"0C"
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:12) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB1947CON.
*>--- test
*> id: pb6488-s1-code-national-constant-2002
*> rules: [SR-13.10.3-2]
*> portable: unverified
*>---
      *> kb/Work PB6488 - at --std 2002 the message cites this edition's own clause, §2002:13.16.12.2 SR1 (the 2023 one is 13.18.12.3 SR1).
      *> kb/Work PB780 - a constant-name is admitted where the CODE clause writes literal-1 (13.10.3 SR2) and then
      *> meets the rules of the literal it stands for (13.10.4 GR1): 13.18.12.3 SR1 "Literal-1 shall be an
      *> alphanumeric literal", and KC stands for the NATIONAL literal N"Q". The alphanumeric form is
      *> conformance/2002/pb780_constant_names_name_programs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780CDN2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb780cdn2002.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-K.
       WORKING-STORAGE SECTION.
       01  KC CONSTANT AS N"Q".
       REPORT SECTION.
       RD  R-K CODE IS KC.
       01  DE-K TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT.
           INITIATE R-K.
           GENERATE DE-K.
           TERMINATE R-K.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb6488-s1-code-national-constant-2014
*> rules: [SR-13.10.3-2]
*> portable: unverified
*>---
      *> kb/Work PB6488 - at --std 2014 the message cites this edition's own clause, §2014:13.18.12.2 SR1 (the 2023 one is 13.18.12.3 SR1).
      *> kb/Work PB780 - a constant-name is admitted where the CODE clause writes literal-1 (13.10.3 SR2) and then
      *> meets the rules of the literal it stands for (13.10.4 GR1): 13.18.12.3 SR1 "Literal-1 shall be an
      *> alphanumeric literal", and KC stands for the NATIONAL literal N"Q". The alphanumeric form is
      *> conformance/2002/pb780_constant_names_name_programs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780CDN2014.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb780cdn2014.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-K.
       WORKING-STORAGE SECTION.
       01  KC CONSTANT AS N"Q".
       REPORT SECTION.
       RD  R-K CODE IS KC.
       01  DE-K TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT.
           INITIATE R-K.
           GENERATE DE-K.
           TERMINATE R-K.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb780-call-numeric-constant
*> rules: [SR-13.10.3-2]
*> portable: unverified
*>---
      *> kb/Work PB780 - a constant-name is admitted where CALL writes literal-1 (13.10.3 SR2) and then meets the
      *> rules of the literal it stands for (13.10.4 GR1 "as if literal-1 ... were written"): 14.9.4.3 SR2 "Literal-1
      *> shall be an alphanumeric or national literal", and K9 stands for the NUMERIC literal 42. The alphanumeric
      *> form is conformance/2002/pb780_constant_names_name_programs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780CN9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K9 CONSTANT AS 42.
       PROCEDURE DIVISION.
           CALL K9.
           STOP RUN.
*>--- test
*> id: pb780-code-national-constant
*> rules: [SR-13.10.3-2]
*> portable: unverified
*>---
      *> kb/Work PB780 - a constant-name is admitted where the CODE clause writes literal-1 (13.10.3 SR2) and then
      *> meets the rules of the literal it stands for (13.10.4 GR1): 13.18.12.3 SR1 "Literal-1 shall be an
      *> alphanumeric literal", and KC stands for the NATIONAL literal N"Q". The alphanumeric form is
      *> conformance/2002/pb780_constant_names_name_programs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780CDN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb780cdn.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-K.
       WORKING-STORAGE SECTION.
       01  KC CONSTANT AS N"Q".
       REPORT SECTION.
       RD  R-K CODE IS KC.
       01  DE-K TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT.
           INITIATE R-K.
           GENERATE DE-K.
           TERMINATE R-K.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb780-constant-as-constant-cycle
*> rules: [SR-13.10.3-2]
*> portable: unverified
*>---
      *> kb/Work PB780 - a constant entry's literal-1 may be another constant-name (13.10.3 SR2;
      *> conformance/2002/pb780_constant_names_slot_witnesses), but 13.10.3 SR5 forbids the value of literal-1 to
      *> "be dependent, directly or indirectly, upon the value of constant-name-1": KA is AS KB and KB is AS KA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780CYC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KA CONSTANT AS KB.
       01  KB CONSTANT AS KA.
       PROCEDURE DIVISION.
           DISPLAY KA.
           STOP RUN.
*>--- test
*> id: pb780-options-fill-constant-not-hex
*> rules: [SR-13.10.3-2]
*> portable: unverified
*>---
      *> kb/Work PB780 - a constant-name is admitted where the OPTIONS INITIALIZE clause writes literal-1 (13.10.3
      *> SR2) and then meets the rules of the literal it stands for (13.10.4 GR1 "as if literal-1 ... were
      *> written"): 11.9.10.3 SR1 "Literal-1 shall specify a one-byte hexadecimal-alphanumeric literal", and KZ
      *> stands for the FORMAT-1 literal "Z", which is not one (the written twin is
      *> pb152-options-initialize-fill-literal-not-hex). The conforming X"nn" form is
      *> conformance/2023/pb780_constant_name_options_fill.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780FZ.
       OPTIONS.
           INITIALIZE WORKING-STORAGE SECTION TO KZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KZ CONSTANT AS "Z".
       01 S PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY S.
           STOP RUN.
*>--- test
*> id: pb780-value-subscript-not-integer-constant
*> rules: [SR-13.10.3-2]
*> portable: unverified
*>---
      *> kb/Work PB780 - an integer constant-name stands for subscript-1 of a Format-2 VALUE clause (13.10.3 SR2;
      *> conformance/2002/pb780_constant_names_literal_operands), and a constant-name substitutes as if its literal
      *> were written (13.10.4 GR1). KX stands for the ALPHANUMERIC literal "2", and 13.18.63.3 SR19 requires
      *> "Subscript-1 and subscript-2 shall be integer numeric literals".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780VSX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KX CONSTANT AS "2".
       01  T.
           05  E PIC X OCCURS 4 VALUE "A" FROM (KX).
       PROCEDURE DIVISION.
           DISPLAY T.
           STOP RUN.
*>--- test
*> id: pb780_constant_names_literal_operands
*> rules: [SR-13.10.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB780 - a constant-name stands where the GRAMMAR used to spell a literal-only operand: the Format-2
      *> VALUE clause's subscript-1 / subscript-2 (13.18.63.2) and an inline method invocation's literal-1 (8.4.3.4.2).
      *> Both were parse errors (COBOL0309 at FROM (K2); COBOL0001 at :: KM).
      *>
      *> RULES (cite.py --check, all OK):
      *> 13.10.3 SR2: "Except in a compiler directive, constant-name-1 may be used anywhere that a format specifies a
      *>   literal of the class and category of constant-name-1."
      *> 13.10.4 GR1: the effect is "as if literal-1 ... were written where constant-name-1 is written".
      *> 13.18.63.3 SR19: "Subscript-1 and subscript-2 shall be integer numeric literals." - so K2 and K3, integer
      *>   constants, stand there.
      *>
      *> DERIVATION. T: 'A' 'B' FROM (K2) has no TO phrase, so it is as if TO (4) were written (13.18.63.4 GR14); the
      *> literals are reused in order until element 4 (GR13): elements 2, 3, 4 = A, B, A. 'Z' FROM (1) TO (1) sets
      *> element 1. T = "ZABA". U: 'P' sets element 1, 'Q' FROM (K2) TO (K3) elements 2 and 3, 'S' element 4: "PQQS".
      *> PB780IC :: KM (Y X) invokes the factory method CAT (KM's value) with Y = "BBB" and X = "AAA", which returns
      *> its two arguments joined: "BBBAAA".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780LO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB780IC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K2 CONSTANT AS 2.
       01  K3 CONSTANT AS 3.
       01  KM CONSTANT AS "CAT".
       01  T.
           05  E PIC X OCCURS 4 VALUE "A" "B" FROM (K2)
               "Z" FROM (1) TO (1).
       01  U.
           05  F PIC X OCCURS 4 VALUE "P" FROM (1) TO (1)
               "Q" FROM (K2) TO (K3) "S" FROM (4).
       01  X   PIC X(3) VALUE "AAA".
       01  Y   PIC X(3) VALUE "BBB".
       01  R   PIC X(6) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "T=" T.
           DISPLAY "U=" U.
           MOVE PB780IC :: KM (Y X) TO R.
           DISPLAY "R=" R.
           GOBACK.
       END PROGRAM PB780LO.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB780IC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. CAT.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L1 PIC X(3).
       01  L2 PIC X(3).
       01  LR PIC X(6).
       PROCEDURE DIVISION USING L1 L2 RETURNING LR.
           STRING L1 L2 DELIMITED BY SIZE INTO LR.
       END METHOD CAT.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS PB780IC.
*>--- test
*> id: pb780_constant_names_name_programs
*> rules: [SR-13.10.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB780 - a constant-name stands wherever a format writes a literal that NAMES a program, a method or a
      *> report code. Each position below was refused before the fix (COBOL1639 "not defined" at CALL, CANCEL and
      *> ADDRESS OF PROGRAM; COBOL1676 at CALL ... AS NESTED; COBOL0866 at INVOKE; COBOL2713 at CODE IS).
      *>
      *> RULES (cite.py --check, all OK):
      *> 13.10.3 SR2: "Except in a compiler directive, constant-name-1 may be used anywhere that a format specifies a
      *>   literal of the class and category of constant-name-1."
      *> 13.10.4 GR1: the effect is "as if literal-1 ... were written where constant-name-1 is written".
      *> The positions: CALL literal-1 (14.9.4.2; SR2 "an alphanumeric or national literal"), CALL literal-1 AS NESTED
      *> (14.9.4.3 SR15), CANCEL literal-1 (14.9.5.2), ADDRESS OF PROGRAM literal-1 (8.4.3.13.2; SR2), INVOKE
      *> object-class-name-1 literal-1 (14.9.23.2; SR3 "If object-class-name-1 is specified, literal-1 shall be
      *> specified") and CODE IS literal-1 (13.18.12.2; SR1 "an alphanumeric literal").
      *>
      *> DERIVATION. KS and KN spell the same program-name, alphanumeric and national (14.9.4.4 GR3 b) through 8.3.2.2),
      *> so CALL KS and CALL KN each activate PB780SUB: "IN SUB" twice. CANCEL KS KN cancels it twice (nothing shown).
      *> ADDRESS OF PROGRAM KS addresses the OUTERMOST program PB780SUB (8.4.3.13.4 GR2), so CALL PP prints "IN SUB".
      *> CALL KT AS NESTED activates the directly contained PB780NST: "IN NESTED". INVOKE PB780CL KM invokes the factory
      *> method GREET: "IN GREET". The report's one detail line is led by its code KC, "Q" (13.18.12.4 GR1), so its
      *> record reads Q + "HELLO": [QHELLO].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780CN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       REPOSITORY.
           CLASS PB780CL.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb780cn.txt".
           SELECT CHK ASSIGN TO "pb780cn.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-K.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  KS CONSTANT AS "PB780SUB".
       01  KN CONSTANT AS N"PB780SUB".
       01  KT CONSTANT AS "PB780NST".
       01  KM CONSTANT AS "GREET".
       01  KC CONSTANT AS "Q".
       01  PP USAGE PROGRAM-POINTER.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(12) VALUE SPACES.
       REPORT SECTION.
       RD  R-K CODE IS KC.
       01  DE-K TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL KS.
           CALL KN.
           CANCEL KS KN.
           SET PP TO ADDRESS OF PROGRAM KS.
           CALL PP.
           CALL KT AS NESTED.
           INVOKE PB780CL KM.
           OPEN OUTPUT RPT.
           INITIATE R-K.
           GENERATE DE-K.
           TERMINATE R-K.
           CLOSE RPT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE (1:WS-I) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780NST.
       PROCEDURE DIVISION.
           DISPLAY "IN NESTED".
           GOBACK.
       END PROGRAM PB780NST.
       END PROGRAM PB780CN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780SUB.
       PROCEDURE DIVISION.
           DISPLAY "IN SUB".
           GOBACK.
       END PROGRAM PB780SUB.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB780CL.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "IN GREET".
       END METHOD GREET.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS PB780CL.
*>--- test
*> id: pb780_constant_names_slot_witnesses
*> rules: [SR-13.10.3-2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB780 - the slot witnesses ConstantNameLiteralPositionDriftTests reads: each statement writes a
      *> constant-name in a literal slot of the grammar that no other golden witnessed. The constant entry's own
      *> literal-1 was REFUSED (COBOL1547 "all operands of the compile-time arithmetic expression shall be ...
      *> numeric") when the constant-name named an alphanumeric or national constant.
      *>
      *> RULES (cite.py --check, all OK):
      *> 13.10.3 SR2: "Except in a compiler directive, constant-name-1 may be used anywhere that a format specifies a
      *>   literal of the class and category of constant-name-1." 13.10.2 specifies literal-1 as the AS operand.
      *> 13.10.4 GR1: the effect is "as if literal-1 ... were written where constant-name-1 is written"; GR2: the
      *>   class and category of constant-name-1 is the same as that of literal-1.
      *> 13.10.3 SR1: an operand that consists of a single numeric literal "is treated as a literal, not as an
      *>   arithmetic-expression", so KG, written AS KF, is the literal 0.25, not the integer GR4 makes of an
      *>   expression.
      *>
      *> DERIVATION. K2 is AS K1, the alphanumeric literal "AAA": "K2=AAA". KX is AS KH, a national constant written
      *> after it: NX = "NAT". KG is 0.25, so KG * 4 = 1: "Q=1". MULTIPLY's literal-2 BY operand (14.9.26.2
      *> Format 2) is KN, 7: 2 * 7 = 14, "M=14". The factory method CAT joins its two arguments,
      *> K1 and K2: "R=AAAAAA". CALL ... AS NESTED passes KN, 7, BY VALUE to PB780WV, whose LV PIC 9(4) shows it:
      *> "LV=0007". SET PP TO ENTRY KE addresses the outermost program PB780WE, so CALL PP shows "IN ENTRY". The
      *> run ends with STOP RUN WITH NORMAL STATUS KZ, KZ being 0. The program's own AS phrase names KP2, which
      *> is AS KP1, the alphanumeric "PB780WS" (11.10.2 literal-1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780WS AS KP2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB780WC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KP2 CONSTANT AS KP1.
       01  KP1 CONSTANT AS "PB780WS".
       01  K1  CONSTANT AS "AAA".
       01  K2  CONSTANT AS K1.
       01  KX  CONSTANT AS KH.
       01  KH  CONSTANT AS N"NAT".
       01  KF  CONSTANT AS 0.25.
       01  KG  CONSTANT AS KF.
       01  KN  CONSTANT AS 7.
       01  KE  CONSTANT AS "PB780WE".
       01  KZ  CONSTANT AS 0.
       01  NX  PIC N(3).
       01  Q   PIC 9.
       01  M   PIC 99.
       01  R   PIC X(6) VALUE SPACES.
       01  PP  USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "K2=" K2.
           MOVE KX TO NX.
           DISPLAY "NX=" NX.
           COMPUTE Q = KG * 4.
           DISPLAY "Q=" Q.
           MULTIPLY 2 BY KN GIVING M.
           DISPLAY "M=" M.
           MOVE PB780WC :: "CAT" (K1 K2) TO R.
           DISPLAY "R=" R.
           CALL "PB780WV" AS NESTED USING BY VALUE KN.
           SET PP TO ENTRY KE.
           CALL PP.
           STOP RUN WITH NORMAL STATUS KZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780WV.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LV PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE LV.
           DISPLAY "LV=" LV.
           GOBACK.
       END PROGRAM PB780WV.
       END PROGRAM PB780WS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB780WE.
       PROCEDURE DIVISION.
           DISPLAY "IN ENTRY".
           GOBACK.
       END PROGRAM PB780WE.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB780WC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. CAT.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L1 PIC X(3).
       01  L2 PIC X(3).
       01  LR PIC X(6).
       PROCEDURE DIVISION USING L1 L2 RETURNING LR.
           STRING L1 L2 DELIMITED BY SIZE INTO LR.
       END METHOD CAT.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS PB780WC.
