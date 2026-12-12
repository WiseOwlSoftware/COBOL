*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1127-inspect-zero-length-delimiter
*> rules: [SR-14.9.22.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1127 - ISO 14.9.22.3 SR3 (cite.py --check 14.9.22.3 "shall not be a zero-length literal" -> OK 3):
      *> a zero-length BEFORE delimiter (literal-2) is refused like every other literal position - it used to
      *> run and change the answer (BEFORE "" tallied the whole item). Expected: COBOL1757 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB1127ZD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "AAXAA".
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           INSPECT X TALLYING N FOR CHARACTERS BEFORE ""
           DISPLAY N
           STOP RUN.
*>--- test
*> id: pb1127-inspect-zero-length-literal
*> rules: [SR-14.9.22.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1127 - ISO 14.9.22.3 SR3 (cite.py --check 14.9.22.3 "shall not be a zero-length literal" -> OK 3):
      *> "Literal-1, literal-2, literal-3, literal-4, or literal-5 shall not be a zero-length literal." A
      *> zero-length TALLYING literal-1 compared against nothing and counted zero; the same screen covers
      *> every literal position. Expected: COBOL1757 (statement-operand-rule) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB1127ZL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "AAXAA".
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           INSPECT X TALLYING N FOR ALL ""
           DISPLAY N
           STOP RUN.
*>--- test
*> id: pb1128-inspect-all-figurative-literal3
*> rules: [SR-14.9.22.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1128 - ISO 14.9.22.3 SR3: "Literal-1, literal-2, literal-3, and literal-4 shall
      *> not be a figurative constant that begins with the word ALL." ALL SPACES begins with the
      *> word; the screen used to test only ALL literal-1 and ALL symbolic-character-1 and bound
      *> this literal-3 as the bare SPACE. (Literal-5 is not named: CONVERTING ... TO ALL "Q" is
      *> legal, 2002/pb1128_inspect_identifier1_class_store.cob.) Expected: COBOL1757
      *> (statement-operand-rule) at every edition - SR3 is unchanged text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB1128ALLFIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "AAAA".
       PROCEDURE DIVISION.
           INSPECT X REPLACING ALL "A" BY ALL SPACES
           DISPLAY X
           STOP RUN.
*>--- test
*> id: pb1127_inspect_constant_name_operands
*> rules: [SR-14.9.22.3-3, SR-14.9.22.3-6, SR-14.9.22.3-9]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1127 - ISO 13.10.3 SR2: "constant-name-1 may be used anywhere that a format specifies a literal"
      *>   (cite.py --check 13.10.3 -> OK 2) and 13.10.4 GR1: the constant-name stands as if its literal were
      *>   written where it is written. INSPECT's literal-1 .. literal-5 positions are such positions, so a
      *>   constant-name there behaves exactly as the literal it names. It was refused COBOL1639 ("not defined").
      *> 14.9.22.3 SR3: "when identifier-1 is of class boolean, the figurative constant is of class boolean and
      *>   only the figurative constant ZERO may be specified" - ZERO itself stays legal (BZ below).
      *> WHY EACH LEG CAN FAIL:
      *>  T  - a constant-name as TALLYING literal-1: "AAXAA" holds four "A".
      *>  R  - as REPLACING literal-1 AND literal-3: A -> Z, one-character constants of one size.
      *>  C  - as CONVERTING literal-4 and literal-5: Z back to A.
      *>  R2 - a TWO-character constant as literal-1 with a literal-3 of the same size (SR6): "AX" -> "QQ".
      *>  B  - a constant-name as a BEFORE delimiter: only the "A" before the first "X" is tallied.
      *>  N  - a NATIONAL constant-name over a national identifier-1 (SR4: all operands national).
      *>  BZ - boolean identifier-1 with the figurative ZERO: B"0101" holds two '0' positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1127CN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "AAXAA".
       01 N PIC 99 VALUE 0.
       01 KA CONSTANT AS "A".
       01 KZ CONSTANT AS "Z".
       01 KAX CONSTANT AS "AX".
       01 KX CONSTANT AS "X".
       01 KN CONSTANT AS N"Q".
       01 NX PIC N(3) VALUE N"QRQ".
       01 B PIC 1(4) VALUE B"0101".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT X TALLYING N FOR ALL KA.
           DISPLAY "T=" N.
           INSPECT X REPLACING ALL KA BY KZ.
           DISPLAY "R=" X.
           INSPECT X CONVERTING KZ TO KA.
           DISPLAY "C=" X.
           INSPECT X REPLACING ALL KAX BY "QQ".
           DISPLAY "R2=" X.
           MOVE "AAXAA" TO X.
           MOVE 0 TO N.
           INSPECT X TALLYING N FOR ALL KA BEFORE KX.
           DISPLAY "B=" N.
           MOVE 0 TO N.
           INSPECT NX TALLYING N FOR ALL KN.
           DISPLAY "N=" N.
           MOVE 0 TO N.
           INSPECT B TALLYING N FOR ALL ZERO.
           DISPLAY "BZ=" N.
           GOBACK.
END PROGRAM PB1127CN.
*>--- test
*> id: pb980-inspect-national-mix
*> rules: [SR-14.9.22.3-4]
*> portable: unverified
*>---
      *> kb/Work PB980's INSPECT sibling. ISO 14.9.22.3 SR4: "If any of identifier-1, identifier-3,
      *> identifier-4, identifier-5, identifier-6, identifier-7, literal-1, literal-2, literal-3,
      *> literal-4, or literal-5 references an elementary data item or literal of class boolean or
      *> national, then all shall reference a data item or literal of class boolean or national,
      *> respectively." The national literal N";" replaces within an alphanumeric identifier-1; before
      *> the fix this compiled clean and ran (XS=[AB;C]). The same rule's boolean arm is the same
      *> predicate (AllOrNothingClass), asked with class boolean.
      *> Class national is a COBOL-2002 introduction, so 85 rejects the LITERAL instead and is not
      *> claimed here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB980NEGI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XS  PIC X(4) VALUE "AB,C".
       PROCEDURE DIVISION.
           INSPECT XS REPLACING ALL "," BY N";"
           DISPLAY "XS=[" XS "]"
           STOP RUN.
*>--- test
*> id: pb1127-inspect-constant-name-replacing-size
*> rules: [SR-14.9.22.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1127 - ISO 14.9.22.3 SR6: "When both literal-1 and literal-3 are specified, they shall be the same size" - a constant-name is a literal here
      *> (13.10.3 SR2), so the one-character KA and the two-character "QQ" violate it. It used to draw COBOL1639 ("not
      *> defined") - the wrong rule - because the operand arm never substituted the constant.
      *> Expected: COBOL0846 (the INSPECT size rule) at 2023, the first edition with constant entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG1127H6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AABCDE".
       01 KA CONSTANT AS "A".
       01 KAB CONSTANT AS "AB".
       PROCEDURE DIVISION.
           INSPECT X REPLACING ALL KA BY "QQ"
           DISPLAY X
           STOP RUN.
*>--- test
*> id: pb1127-inspect-constant-name-characters-by
*> rules: [SR-14.9.22.3-7]
*> portable: unverified
*>---
      *> kb/Work PB1127 - ISO 14.9.22.3 SR7: "When the CHARACTERS phrase is specified, literal-3 shall be one character in length" - the two-character constant
      *> KAB is literal-3 here (13.10.3 SR2). It used to draw COBOL1639 instead of the SR7 violation.
      *> Expected: COBOL0846 (the INSPECT size rule) at 2023, the first edition with constant entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG1127H7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AABCDE".
       01 KA CONSTANT AS "A".
       01 KAB CONSTANT AS "AB".
       PROCEDURE DIVISION.
           INSPECT X REPLACING CHARACTERS BY KAB
           DISPLAY X
           STOP RUN.
*>--- test
*> id: pb1127-inspect-constant-name-converting-size
*> rules: [SR-14.9.22.3-9]
*> portable: unverified
*>---
      *> kb/Work PB1127 - ISO 14.9.22.3 SR9: "When both literal-4 and literal-5 are specified they shall be the same size except when literal-5 is a figurative
      *> constant" - the two-character constant KAB against the one-character "Q" (13.10.3 SR2). It used to draw
      *> COBOL1639 instead of the SR9 violation.
      *> Expected: COBOL0846 (the INSPECT size rule) at 2023, the first edition with constant entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG1127H9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AABCDE".
       01 KA CONSTANT AS "A".
       01 KAB CONSTANT AS "AB".
       PROCEDURE DIVISION.
           INSPECT X CONVERTING KAB TO "Q"
           DISPLAY X
           STOP RUN.
