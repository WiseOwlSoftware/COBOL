*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: any-length-bad-picture
*> rules: [SR-13.18.2.3-1]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.2.3 SR1: the PICTURE character-string of an ANY LENGTH entry shall be exactly ONE
*> instance of the picture symbol 'N', 'X', or '1' - PIC X(2) violates SR1 (COBOL1542), even in the
*> otherwise SR2-legal contained-program placement.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALNBPP9AL.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALNBPCP9AL.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(2) ANY LENGTH.
PROCEDURE DIVISION USING L.
M.
    EXIT PROGRAM.
END PROGRAM ALNBPCP9AL.
END PROGRAM ALNBPP9AL.
*>--- test
*> id: pb1210-any-length-constant-two-instances
*> rules: [SR-13.18.2.3-1]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.2.3 SR1: the PICTURE character-string of an ANY LENGTH entry shall be ONE instance
*> of the picture symbol 'N', 'X', or '1'. 13.18.40.3 SR6: a parenthesized integer may be a constant-name and
*> "indicates the number of consecutive occurrences of the symbol", so PIC X(TWO-CHARS) with TWO-CHARS = 2 is
*> TWO instances of X and violates SR1 (COBOL1542). The single-instance test reads the RESOLVED count, so a
*> count of 1 in any spelling is accepted (pb1210_any_length_count_one_spellings) and a count of 2 never is.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1210NEGMAIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TWO-CHARS CONSTANT GLOBAL AS 2.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1210NEGSUB.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(TWO-CHARS) ANY LENGTH.
PROCEDURE DIVISION USING L.
M.
    EXIT PROGRAM.
END PROGRAM PB1210NEGSUB.
END PROGRAM PB1210NEGMAIN.
*>--- test
*> id: pb1210_any_length_count_one_spellings
*> rules: [SR-13.18.2.3-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 13.18.2.3 SR1: "The character-string specified in that PICTURE clause shall be one instance
      *> of the picture symbol 'N', 'X', or '1'." 13.18.40.3 SR6: the parenthesized integer "indicates the
      *> number of consecutive occurrences of the symbol", so X(01) and X(001) are ONE instance of X and
      *> satisfy SR1 exactly as X does (kb/Work PB1210: they were refused COBOL1542 by a closed list of
      *> six spellings while the DYNAMIC LENGTH twin accepted them). Expected (derived, 13.18.2.4 GR1 /
      *> 14.8.2.3.2 2) d): each formal takes the length of its argument - LEN=03 VAL=XYZ, LEN=08 VAL=WXYZABCD,
      *> then the X(001) formal LEN=03 VAL=XYZ. A refusal, or a one-character window, fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1210MAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A3 PIC XXX VALUE "XYZ".
       01 A8 PIC X(8) VALUE "WXYZABCD".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB1210S1" USING A3.
           CALL "PB1210S1" USING A8.
           CALL "PB1210S2" USING A3.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1210S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       LINKAGE SECTION.
       01 L PIC X(01) ANY LENGTH.
       PROCEDURE DIVISION USING L.
       S1.
           MOVE FUNCTION LENGTH(L) TO N.
           DISPLAY "LEN=" N " VAL=" L.
           EXIT PROGRAM.
       END PROGRAM PB1210S1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1210S2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       LINKAGE SECTION.
       01 L PIC X(001) ANY LENGTH.
       PROCEDURE DIVISION USING L.
       S2.
           MOVE FUNCTION LENGTH(L) TO N.
           DISPLAY "LEN=" N " VAL=" L.
           EXIT PROGRAM.
       END PROGRAM PB1210S2.
       END PROGRAM PB1210MAIN.
*>--- test
*> id: pb1210_dynamic_length_count_one_spellings
*> rules: [SR-13.18.2.3-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO 13.18.19.3 SR1: "The character-string specified in that PICTURE clause shall be one instance
      *> of the picture symbol 'N', or 'X'." 13.18.40.3 SR6: the parenthesized integer "indicates the number
      *> of consecutive occurrences of the symbol", so X, X(1), X(01) and N(001) are each ONE instance and every
      *> spelling is accepted (kb/Work PB1210: DYNAMIC LENGTH and ANY LENGTH now ask ONE predicate). Expected
      *> (derived, 13.18.19.4 1): the length varies with the value moved in, and 15.50.4 6): FUNCTION LENGTH of
      *> a dynamic-length elementary item is "the current length of argument-1 in bytes": the X(01) and X(001)
      *> items holding five characters give LEN=05, the national item N(001) holding three characters (two bytes
      *> each) gives LEN=06. A refusal fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1210DYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC X(01) DYNAMIC LENGTH.
       01 D2 PIC X(001) DYNAMIC LENGTH.
       01 D3 PIC N(001) DYNAMIC LENGTH.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "HELLO" TO D1.
           MOVE "WORLD" TO D2.
           MOVE N"ABC" TO D3.
           MOVE FUNCTION LENGTH(D1) TO N.
           DISPLAY "LEN=" N " VAL=" D1.
           MOVE FUNCTION LENGTH(D2) TO N.
           DISPLAY "LEN=" N " VAL=" D2.
           MOVE FUNCTION LENGTH(D3) TO N.
           DISPLAY "LEN=" N.
           GOBACK.
END PROGRAM PB1210DYN.
*>--- test
*> id: any-length-outermost
*> rules: [SR-13.18.2.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.2.3 SR2 + NOTE: the ANY LENGTH clause may be specified only in the linkage
*> section of a FUNCTION, a CONTAINED program, or a non-property METHOD - never an OUTERMOST program
*> (a prototype-less CALL cannot associate arguments with an ANY LENGTH formal). COBOL1542.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALNOUTP9AL.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X ANY LENGTH.
PROCEDURE DIVISION USING L.
MAIN.
    STOP RUN.
END PROGRAM ALNOUTP9AL.
*>--- test
*> id: oo_any_length
*> rules: [SR-13.18.2.3-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:13.18.2 ANY LENGTH — a METHOD's LINKAGE formal whose length tracks each
      *> activation's argument (GR1): INVOKEd BY REFERENCE with an X(3) and an X(8) argument, the
      *> method's FUNCTION LENGTH and the item's content prove n = 3 then n = 8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALMAINP9AL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ALCLSP9AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE ALCLSP9AL.
       01 A3 PIC XXX VALUE "ABC".
       01 A8 PIC X(8) VALUE "ABCDEFGH".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE ALCLSP9AL "NEW" RETURNING OBJ.
           INVOKE OBJ "SHOW" USING A3.
           INVOKE OBJ "SHOW" USING A8.
           GOBACK.
       END PROGRAM ALMAINP9AL.

       IDENTIFICATION DIVISION.
       CLASS-ID. ALCLSP9AL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC 99.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
       MAIN.
           MOVE FUNCTION LENGTH(L) TO N.
           DISPLAY "LEN=" N " VAL=" L.
       END METHOD SHOW.
       END OBJECT.
       END CLASS ALCLSP9AL.
*>--- test
*> id: any_length_contained
*> rules: [SR-13.18.2.3-3, GR-13.18.2.4-1, FMT-13.18.2.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:13.18.2 ANY LENGTH — a CONTAINED program's LINKAGE formal (SR2/SR3): two CALLs
      *> with different-width BY REFERENCE arguments; the callee's FUNCTION LENGTH tracks each caller
      *> argument (GR1 — the callee sees the CALLER's full string, never a Pic.Length window).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALCALLP9AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A3 PIC XXX VALUE "XYZ".
       01 A8 PIC X(8) VALUE "WXYZABCD".
       PROCEDURE DIVISION.
       MAIN.
           CALL "ALSUBP9AL" USING A3.
           CALL "ALSUBP9AL" USING A8.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALSUBP9AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
       SUBMAIN.
           MOVE FUNCTION LENGTH(L) TO N.
           DISPLAY "LEN=" N " VAL=" L.
           EXIT PROGRAM.
       END PROGRAM ALSUBP9AL.
       END PROGRAM ALCALLP9AL.
*>--- test
*> id: pb1167_any_length_returning
*> rules: [SR-13.18.2.3-3, GR-13.18.2.4-1, GR-14.8.3.3-L3.4, GR-14.8.3.3-L3.5]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1167 -- an ANY LENGTH RETURNING item of a METHOD and of a CONTAINED program.
      *> ISO 13.18.2.3 SR3 (cite.py --check 13.18.2.3 "If the source element containing the ANY LENGTH clause
      *> is a contained program or is a method" -> OK 13.18.2.3 3)) admits the subject of the clause as the
      *> RETURNING item of the procedure division header, and 13.18.2.4 GR1 b) (cite.py --check 13.18.2.4
      *> "where n is the length of the corresponding argument or returning item of the activating runtime
      *> element" -> OK 13.18.2.4 1) b)) makes the item "n repetitions of the picture symbol" where n is the
      *> length of the ACTIVATOR's receiving item.  14.8.3.3 rule 5 (cite.py --check 14.8.3.3 "If the
      *> sending operand is described with the ANY LENGTH clause, the length of the sending operand is
      *> considered to match the length of the receiving operand" -> OK 14.8.3.3 5)) is the same fact at the
      *> delivery.  The activated element therefore sees n BEFORE its first statement, and a MOVE to the item
      *> fills n positions (14.6.8.5: alphanumeric receivers are "aligned at the leftmost character position
      *> ... with space fill or truncation to the right"):
      *>   GETV into X(3)        n=3  "AB" -> [AB ]            GETS into X(5)   n=5  "ABCDEFGH" -> [ABCDE]
      *>   GETN into N(3)        n=3  N"HELLO" -> [HEL]         GETB into 1(4)   n=4  B"1011" -> [1011]
      *>   GETV into a 6-byte alphanumeric GROUP (14.8.3.2: an alphanumeric group is a conforming receiver)
      *>                         n=6  "AB" -> [AB    ]
      *>   program path: NRET RETURNING the ANY LENGTH formal AL of its caller NFIX (n is AL's own length, 5,
      *>   which NFIX got from R5 -- an ANY LENGTH RECEIVER); NNAT into N(3).
      *> Accepted from 2014 (kb/Work PB5611): the program path's CALL "NRET" AS NESTED RETURNING AL is refused at
      *> COBOL-2002, whose CALL forbids an ANY LENGTH operand in every format: "Identifier-2, identifier-3, and
      *> identifier-4 shall not be described with the ANY LENGTH clause" (§2002:14.8.4.2 SR10).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1167AL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1167C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1167C.
       01 R5 PIC X(5).
       01 R3 PIC X(3).
       01 N3 PIC N(3).
       01 B4 PIC 1(4).
       01 GR.
          05 GA PIC X(2).
          05 GB PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1167C "NEW" RETURNING O.
           INVOKE O "GETV" RETURNING R3.
           DISPLAY "R3=[" R3 "]".
           INVOKE O "GETS" RETURNING R5.
           DISPLAY "R5=[" R5 "]".
           INVOKE O "GETN" RETURNING N3.
           DISPLAY "N3=[" N3 "]".
           INVOKE O "GETB" RETURNING B4.
           DISPLAY "B4=[" B4 "]".
           INVOKE O "GETV" RETURNING GR.
           DISPLAY "GR=[" GR "]".
           CALL "NFIX" AS NESTED USING R5.
           CALL "NNAT" AS NESTED RETURNING N3.
           DISPLAY "N3=[" N3 "]".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NFIX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AL PIC X ANY LENGTH.
       PROCEDURE DIVISION USING AL.
           CALL "NRET" AS NESTED RETURNING AL.
           DISPLAY "AL=[" AL "]".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NRET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "NRETLEN=" FUNCTION LENGTH(R).
           MOVE "ZYXWVUTS" TO R.
           GOBACK.
       END PROGRAM NRET.
       END PROGRAM NFIX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NNAT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC N ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "NNATLEN=" FUNCTION LENGTH(R).
           MOVE N"HELLO" TO R.
           GOBACK.
       END PROGRAM NNAT.
       END PROGRAM PB1167AL.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1167C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "GETV LEN=" FUNCTION LENGTH(R).
           MOVE "AB" TO R.
       END METHOD GETV.
       METHOD-ID. GETS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "GETS LEN=" FUNCTION LENGTH(R).
           MOVE "ABCDEFGH" TO R.
       END METHOD GETS.
       METHOD-ID. GETN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC N ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "GETN LEN=" FUNCTION LENGTH(R).
           MOVE N"HELLO" TO R.
       END METHOD GETN.
       METHOD-ID. GETB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 1 ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "GETB LEN=" FUNCTION LENGTH(R).
           MOVE B"1011" TO R.
       END METHOD GETB.
       END OBJECT.
       END CLASS PB1167C.
*>--- test
*> id: l1-any-length-function-returning
*> rules: [SR-13.18.2.3-4]
*> portable: unverified
*>---
      *> ISO §2023:13.18.2.3 SR4 — a FUNCTION's ANY LENGTH item used as its
      *> RETURNING item is refused.
      *>   cite.py --check 13.18.2.3 "If the source element containing the
      *>     ANY LENGTH clause is a function, the subject of the entry
      *>     shall be referenced in its procedure division header as a
      *>     formal parameter with the BY REFERENCE phrase." -> OK 4)
      *> SR3 b) admits "the returning item" for a CONTAINED PROGRAM or a
      *> METHOD only; SR4 gives a FUNCTION no such arm. L1ALFR01's L-R is
      *> ANY LENGTH and appears in the header ONLY after RETURNING (the
      *> formal L is an ordinary fixed-length item), so the source element
      *> violates SR4 and must be rejected. The sibling SR2 arms (outermost
      *> program, group subject, class linkage) are each satisfied here:
      *> L-R is an elementary level-1 LINKAGE entry of a function with a
      *> one-symbol PICTURE (SR1).
      *> 2002 is the floor: FUNCTION-ID and ANY LENGTH are COBOL-2002.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. L1ALFR01.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L   PIC X(4).
       01 L-R PIC X ANY LENGTH.
       PROCEDURE DIVISION USING BY REFERENCE L RETURNING L-R.
       F-MAIN.
           MOVE L TO L-R.
           GOBACK.
       END FUNCTION L1ALFR01.
*>--- test
*> id: l1-any-length-function-unreferenced
*> rules: [SR-13.18.2.3-4]
*> portable: unverified
*>---
      *> ISO §2023:13.18.2.3 SR4 — a FUNCTION's ANY LENGTH item that the
      *> procedure division header does not reference at all is refused.
      *>   cite.py --check 13.18.2.3 "If the source element containing the
      *>     ANY LENGTH clause is a function, the subject of the entry
      *>     shall be referenced in its procedure division header as a
      *>     formal parameter with the BY REFERENCE phrase." -> OK 4)
      *> L1ALFU01 declares two ANY LENGTH items. A is referenced as a
      *> BY REFERENCE formal (the legal arm, SR4 satisfied); M is named
      *> nowhere in the header, so SR4's "shall be referenced" is
      *> violated for M and the source element must be rejected. The SR2
      *> arms are satisfied (elementary level-1 LINKAGE entries of a
      *> function, one-symbol PICTUREs).
      *> 2002 is the floor: FUNCTION-ID and ANY LENGTH are COBOL-2002.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. L1ALFU01.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A   PIC X ANY LENGTH.
       01 M   PIC X ANY LENGTH.
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE A RETURNING L-R.
       F-MAIN.
           MOVE FUNCTION LENGTH(A) TO L-R.
           GOBACK.
       END FUNCTION L1ALFU01.
