*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb288_call_argument_scale_landing
*> rules: [GR-14.2.3-9, GR-14.2.3-10, GR-14.2.3-11]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB288 - ISO 14.2.3 GR9/GR10: a CALL argument crossing to a NUMERIC formal
      *> parameter IS "a COMPUTE statement without the ROUNDED phrase" whose receiving operand is
      *> a data item of the FORMAL's own description (GR9's NESTED/prototyped branch allocates
      *> exactly that record; GR10's BY VALUE record is the same shape), and GR11 resolves every
      *> reference to the formal through that same linkage description. So a magnitude the formal
      *> cannot hold is 14.7.5 case 3 - "after radix point alignment ... further from zero than
      *> permitted for the associated resultant data item" - whose no-SIZE-ERROR-phrase disposition
      *> with EC-SIZE checking off is documented in CONFORMANCE.md DOC-A.1-70: execution continues
      *> and the receiver takes the LOW-ORDER digits of the result aligned at its scale. It is
      *> never the two's complement of an Int128 intermediate, which is not any rule.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>  REF/VAL rows 1-3 - the argument is 10**30 (14.8.2 admits the 31-digit literal; 8.3.3.3.2
      *>    requires 1 through 31 digits). The formal is PIC S9(9)V9(9), so the result aligned at
      *>    scale 9 is 10**39 and the receiver's 18 digit positions keep its low-order 18, all of
      *>    them zero => +000000000.000000000. The fixed-point and floating spellings denote the
      *>    same value and MUST AGREE; BY VALUE (GR10) and BY CONTENT (GR9) MUST AGREE too - they
      *>    are the same COMPUTE into the same description.
      *>  REF/VAL rows 4-5 - the binary64 lane. COMPUTE F = 1.0E+30 has no ROUNDED phrase, so
      *>    14.7.4.3 r2/r10 store the binary64 NEARER TO ZERO than 10**30 (kb/Work PB1196): the
      *>    double nearest 10**30 is 1000000000000000019884624838656, above it, and its predecessor
      *>    (one ulp = 2**47 below) is 999999999999999879147136483328. At scale 9 that is
      *>    999999999999999879147136483328000000000 and the low-order 18 digits are
      *>    136483328000000000 => +136483328.000000000. The two arms MUST AGREE.
      *>  SML - 123456789012345678 into PIC S9(4)V99: aligned at scale 2 that is
      *>    12345678901234567800, low-order 6 digits 567800 => +5678.00.
      *>  MOV/CMP - the inline comparators. GR9 names a COMPUTE, and 14.9.25.4 GR6's MOVE keeps the
      *>    same low-order digits here, so all three rows MUST print the same characters. This is
      *>    the one-rule assertion: the crossing is not a second, weaker store rule.
      *>  Last REF - the control. 123.456 fits the formal, so the landing is exact and NOT a
      *>    blanket zero => +000000123.456000000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB288A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-LONG.
       01 CHK PIC S9(4)V99.
       01 E2 PIC +9(4).99.
       PROCEDURE DIVISION.
           COMPUTE F = 1.0E+30
           CALL "PB288B" AS NESTED USING BY CONTENT
               1000000000000000000000000000000
           CALL "PB288B" AS NESTED USING BY CONTENT 1.0E+30
           CALL "PB288C" AS NESTED USING BY VALUE
               1000000000000000000000000000000
           CALL "PB288B" AS NESTED USING BY CONTENT (F + 0)
           CALL "PB288C" AS NESTED USING BY VALUE (F + 0)
           CALL "PB288D" AS NESTED USING BY CONTENT 123456789012345678
           MOVE 123456789012345678 TO CHK
           MOVE CHK TO E2
           DISPLAY "MOV=" E2
           COMPUTE CHK = 123456789012345678
           MOVE CHK TO E2
           DISPLAY "CMP=" E2
           CALL "PB288B" AS NESTED USING BY CONTENT 123.456
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB288B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC +9(9).9(9).
       LINKAGE SECTION.
       01 LR PIC S9(9)V9(9).
       PROCEDURE DIVISION USING LR.
           MOVE LR TO E1
           DISPLAY "REF=" E1
           GOBACK.
       END PROGRAM PB288B.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB288C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E3 PIC +9(9).9(9).
       LINKAGE SECTION.
       01 LV PIC S9(9)V9(9).
       PROCEDURE DIVISION USING BY VALUE LV.
           MOVE LV TO E3
           DISPLAY "VAL=" E3
           GOBACK.
       END PROGRAM PB288C.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB288D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E4 PIC +9(4).99.
       LINKAGE SECTION.
       01 LD PIC S9(4)V99.
       PROCEDURE DIVISION USING LD.
           MOVE LD TO E4
           DISPLAY "SML=" E4
           GOBACK.
       END PROGRAM PB288D.
       END PROGRAM PB288A.
*>--- test
*> id: pb3587_content_group_formal_usage_values_below_2002
*> rules: [GR-14.2.3-9, GR-14.9.25.4-4]
*>---
*> kb/Work PB3587, the negative of pb3587_content_group_formal_usage_values: USAGE BIT is a
*> COBOL-2002 introduction, so a Format-1 CALL that passes a usage-bit item BY CONTENT is
*> refused at COBOL-85 by name (the PICTURE symbol 1 is not a 1985 symbol) and accepted
*> from 2002 on.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3587N1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E8 PIC 1(8) USAGE BIT VALUE B"10100101".
PROCEDURE DIVISION.
MAIN.
    CALL "PB3587N2" USING BY CONTENT E8
    STOP RUN.
END PROGRAM PB3587N1.
*>--- test
*> id: pb3562_content_group_formal_usage_values
*> rules: [GR-14.2.3-9, GR-14.9.25.4-4, RV-15.13.4-1]
*> accept: [2002, 2014, 2023]
*>---
*> kb/Work PB3562. ISO 14.2.3 GR9, second regime: for "a program and the
*> NESTED phrase", "a method" and "a function", a BY CONTENT argument is
*> moved into a record of the FORMAL's description. When the formal is
*> a GROUP, that is 14.9.25.4 GR4's non-elementary move:
*>   cite.py --check 14.9.25.4 "there is no conversion of data from one form of internal representation to another"
*>   -> OK  14.9.25.4 4)  (General rules)
*> so a USAGE BIT or USAGE NATIONAL argument, and the value of a boolean
*> or national function (usage bit / usage national, 15.2 2) and 3)),
*> arrive as their REPRESENTATION, the packed bits or the UTF-16BE pairs
*> a MOVE of the same sender to that group deposits, never as the
*> '0'/'1' characters or the one-byte-a-position text of their operand
*> form. The group formals LG (an alphanumeric group of eight one-bit
*> items, 13.18.60.4 1)) and LN (a group holding a PIC N(2) item) show it.
*> EXPECTED OUTPUT, derived line by line (E8 holds B"10100101", NI holds
*> N"AB"; 165 = X"A5" = 10100101):
*>   C:G1  CALL .. AS NESTED, BY CONTENT E8 into LG        -> 10100101
*>   C:G2  BY CONTENT FUNCTION BOOLEAN-OF-INTEGER(165 8)   -> 10100101
*>   C:N1  BY CONTENT NI into LN                           -> AB
*>   C:N2  BY CONTENT FUNCTION NATIONAL-OF("GH")           -> GH
*>   I:G1  INVOKE O "MG" USING BY CONTENT E8               -> 10100101
*>   I:G2  INVOKE .. BY CONTENT FUNCTION BOOLEAN-OF-INTEGER(165 8)
*>                                                         -> 10100101
*>   I:N1  INVOKE O "MN" USING BY CONTENT NI               -> AB
*>   I:N2  INVOKE .. BY CONTENT FUNCTION NATIONAL-OF("GH") -> GH
*> (Before the fix: 00110001 for both G legs, and the national legs
*> showed the argument's characters read as UTF-16BE pairs.)
IDENTIFICATION DIVISION.
CLASS-ID. PB3562K INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. CLASS BASE CLASS PB3562K.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. MG.
DATA DIVISION.
LINKAGE SECTION.
01 LG USAGE BIT.
   05 LB OCCURS 8 TIMES PIC 1.
PROCEDURE DIVISION USING LG.
    IF LB(1) = B"1" AND LB(2) = B"0" AND LB(3) = B"1" AND LB(4) =
       B"0" AND LB(5) = B"0" AND LB(6) = B"1" AND LB(7) = B"0" AND
       LB(8) = B"1"
       DISPLAY "I:G T" ELSE DISPLAY "I:G F" END-IF
    GOBACK.
END METHOD MG.
IDENTIFICATION DIVISION.
METHOD-ID. MN.
DATA DIVISION.
LINKAGE SECTION.
01 LN.
   05 LM PIC N(2).
PROCEDURE DIVISION USING LN.
    IF LM = N"AB" DISPLAY "I:N AB" ELSE IF LM = N"GH" DISPLAY "I:N GH" ELSE DISPLAY "I:N ??" END-IF END-IF
    GOBACK.
END METHOD MN.
END OBJECT.
END CLASS PB3562K.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3562M.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS PB3562K.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE PB3562K.
01 E8 PIC 1(8) USAGE BIT VALUE B"10100101".
01 NI PIC N(2) VALUE N"AB".
PROCEDURE DIVISION.
MAIN.
    CALL "PB3562G" AS NESTED USING BY CONTENT E8
    CALL "PB3562G" AS NESTED USING BY CONTENT FUNCTION
        BOOLEAN-OF-INTEGER(165 8)
    CALL "PB3562N" AS NESTED USING BY CONTENT NI
    CALL "PB3562N" AS NESTED USING BY CONTENT FUNCTION
        NATIONAL-OF("GH")
    INVOKE PB3562K "NEW" RETURNING O
    INVOKE O "MG" USING BY CONTENT E8
    INVOKE O "MG" USING BY CONTENT FUNCTION
        BOOLEAN-OF-INTEGER(165 8)
    INVOKE O "MN" USING BY CONTENT NI
    INVOKE O "MN" USING BY CONTENT FUNCTION NATIONAL-OF("GH")
    GOBACK.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3562G.
DATA DIVISION.
LINKAGE SECTION.
01 LG USAGE BIT.
   05 LB OCCURS 8 TIMES PIC 1.
PROCEDURE DIVISION USING LG.
    IF LB(1) = B"1" AND LB(2) = B"0" AND LB(3) = B"1" AND LB(4) =
       B"0" AND LB(5) = B"0" AND LB(6) = B"1" AND LB(7) = B"0" AND
       LB(8) = B"1"
       DISPLAY "C:G T" ELSE DISPLAY "C:G F" END-IF
    GOBACK.
END PROGRAM PB3562G.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3562N.
DATA DIVISION.
LINKAGE SECTION.
01 LN.
   05 LM PIC N(2).
PROCEDURE DIVISION USING LN.
    IF LM = N"AB" DISPLAY "C:N AB" ELSE IF LM = N"GH" DISPLAY "C:N GH" ELSE DISPLAY "C:N ??" END-IF END-IF
    GOBACK.
END PROGRAM PB3562N.
END PROGRAM PB3562M.
*>--- test
*> id: pb3587_content_group_formal_usage_values
*> rules: [GR-14.2.3-9, GR-14.9.25.4-4, RV-15.13.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*> main: yes
*>---
*> kb/Work PB3587, the channels pb3562_content_group_formal_usage_values leaves: the argument
*> channels into a PLAIN-GROUP formal that cannot see the formal at compile time, and the
*> INVOKE literal. ISO 14.2.3 GR9, first regime: "If the activated runtime element is a
*> program for which there is no program-specifier in the REPOSITORY paragraph of the
*> activating runtime element and there is no NESTED phrase specified on the CALL
*> statement, this allocated record is of the same length as the argument ... That argument
*> is moved to this allocated record without conversion":
*>   cite.py --check 14.2.3 "That argument is moved to this allocated record without conversion"
*>   -> OK  14.2.3 9)  (General rules)
*> and the second regime (a program with a program-specifier, a function, a method) moves it
*> to a record of the formal's description by "a MOVE statement". A move to a group is
*> 14.9.25.4 GR4's, which converts nothing:
*>   cite.py --check 14.9.25.4 "except that there is no conversion of data from one form of internal representation to another"
*>   -> OK  14.9.25.4 4)  (General rules)
*> so whatever the lane, a USAGE BIT or USAGE NATIONAL sender arrives in a group formal as
*> its REPRESENTATION (the packed bits, the UTF-16BE pairs), never as the '0'/'1' or
*> one-character-a-position text it is written with. Each leg below has the group formal
*> LG (an alphanumeric group of eight one-bit items, 13.18.60.4 1)) or LN (a group holding a
*> PIC N(2) item). E8 holds B"10100101", NI N"AB", NA N"ABCD".
*> EXPECTED OUTPUT, derived line by line:
*>   F:1  Format-1 CALL "PB3587FG" USING BY CONTENT E8 (no program-specifier)   -> F:G T
*>   F:2  Format-1 CALL "PB3587FN" USING BY CONTENT NI                          -> F:N AB
*>   F:3  Format-1 CALL "PB3587FN" USING BY CONTENT NA(2:2), the slice N"BC"    -> F:N BC
*>   S:1  CALL PB3587SG (a program-specifier; the details are the prototype below,
*>        12.3.8.4 GR10 b); the record is the formal's description) BY CONTENT E8      -> S:G T
*>   S:2  ... BY CONTENT FUNCTION BOOLEAN-OF-INTEGER(165 8) (165 = X"A5")       -> S:G T
*>   S:3  CALL PB3587SN BY CONTENT NI                                           -> S:N AB
*>   S:4  ... BY CONTENT FUNCTION NATIONAL-OF("GH")                             -> S:N GH
*>   S:5  ... BY CONTENT N"AB" (a national literal is usage national, 8.3.3.5.4 GR3 a)) -> S:N AB
*>   I:1  INVOKE O "MN" USING BY CONTENT N"AB"                                  -> I:N AB
*>   I:2  INVOKE O "MN" USING BY CONTENT N"GH"                                  -> I:N GH
*> (Before the fix F:1 and S:1, S:2 showed the group as the text '1' of the bit item, F:2, F:3,
*> S:3, S:4, S:5 and I:1, I:2 showed mojibake: the argument's characters read as UTF-16BE pairs.)
*> kb/Work PB2103 - 12.3.8.3 SR14: PB3587SG, PB3587SN are defined AFTER the REPOSITORY
*> paragraph that names them, so no definition was "specified previously"; the program prototype
*> definitions ahead of every unit (10.6.2 SR1) supply 12.3.8.4 GR10 b)'s details.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3587SG IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 LG USAGE BIT.
   05 LB OCCURS 8 TIMES PIC 1.
PROCEDURE DIVISION USING LG.
END PROGRAM PB3587SG.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3587SN IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 LN.
   05 LM PIC N(2).
PROCEDURE DIVISION USING LN.
END PROGRAM PB3587SN.
IDENTIFICATION DIVISION.
CLASS-ID. PB3587K INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. CLASS BASE CLASS PB3587K.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. MN.
DATA DIVISION.
LINKAGE SECTION.
01 LN.
   05 LM PIC N(2).
PROCEDURE DIVISION USING LN.
    IF LM = N"AB" DISPLAY "I:N AB" ELSE IF LM = N"GH" DISPLAY "I:N GH" ELSE DISPLAY "I:N ??" END-IF END-IF
    GOBACK.
END METHOD MN.
END OBJECT.
END CLASS PB3587K.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3587M.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS PB3587K
    PROGRAM PB3587SG
    PROGRAM PB3587SN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE PB3587K.
01 E8 PIC 1(8) USAGE BIT VALUE B"10100101".
01 NI PIC N(2) VALUE N"AB".
01 NA PIC N(4) VALUE N"ABCD".
PROCEDURE DIVISION.
MAIN.
    CALL "PB3587FG" USING BY CONTENT E8
    CALL "PB3587FN" USING BY CONTENT NI
    CALL "PB3587FN" USING BY CONTENT NA(2:2)
    CALL PB3587SG USING BY CONTENT E8
    CALL PB3587SG USING BY CONTENT FUNCTION BOOLEAN-OF-INTEGER(165 8)
    CALL PB3587SN USING BY CONTENT NI
    CALL PB3587SN USING BY CONTENT FUNCTION NATIONAL-OF("GH")
    CALL PB3587SN USING BY CONTENT N"AB"
    INVOKE PB3587K "NEW" RETURNING O
    INVOKE O "MN" USING BY CONTENT N"AB"
    INVOKE O "MN" USING BY CONTENT N"GH"
    STOP RUN.
END PROGRAM PB3587M.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3587FG.
DATA DIVISION.
LINKAGE SECTION.
01 LG USAGE BIT.
   05 LB OCCURS 8 TIMES PIC 1.
PROCEDURE DIVISION USING LG.
    IF LB(1) = B"1" AND LB(2) = B"0" AND LB(3) = B"1" AND LB(4) =
       B"0" AND LB(5) = B"0" AND LB(6) = B"1" AND LB(7) = B"0" AND
       LB(8) = B"1"
       DISPLAY "F:G T" ELSE DISPLAY "F:G F" END-IF
    GOBACK.
END PROGRAM PB3587FG.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3587FN.
DATA DIVISION.
LINKAGE SECTION.
01 LN.
   05 LM PIC N(2).
PROCEDURE DIVISION USING LN.
    IF LM = N"AB" DISPLAY "F:N AB" ELSE IF LM = N"BC" DISPLAY "F:N BC" ELSE DISPLAY "F:N ??" END-IF END-IF
    GOBACK.
END PROGRAM PB3587FN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3587SG.
DATA DIVISION.
LINKAGE SECTION.
01 LG USAGE BIT.
   05 LB OCCURS 8 TIMES PIC 1.
PROCEDURE DIVISION USING LG.
    IF LB(1) = B"1" AND LB(2) = B"0" AND LB(3) = B"1" AND LB(4) =
       B"0" AND LB(5) = B"0" AND LB(6) = B"1" AND LB(7) = B"0" AND
       LB(8) = B"1"
       DISPLAY "S:G T" ELSE DISPLAY "S:G F" END-IF
    GOBACK.
END PROGRAM PB3587SG.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3587SN.
DATA DIVISION.
LINKAGE SECTION.
01 LN.
   05 LM PIC N(2).
PROCEDURE DIVISION USING LN.
    IF LM = N"AB" DISPLAY "S:N AB" ELSE IF LM = N"GH" DISPLAY "S:N GH" ELSE DISPLAY "S:N ??" END-IF END-IF
    GOBACK.
END PROGRAM PB3587SN.
*>--- test
*> id: pb1145-procedure-header-formal-repeated
*> rules: [SR-14.2.2-1]
*> portable: unverified
*>---
      *> kb/Work PB1145 - ISO 14.2.2 SR1: "A particular user-defined word
      *>   shall not appear more than once as data-name-1." A repeated
      *>   USING parameter used to reach the backend as a duplicate carrier
      *>   member (CS0102); it is now a COBOL2648 diagnostic.
      *> cite.py --check 14.2.2 "A particular user-defined word shall not
      *>   appear more than once as data-name-1" -> OK  14.2.2 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1145A.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(3).
       PROCEDURE DIVISION USING A A.
           GOBACK.
*>--- test
*> id: pb4463-using-parameter-not-linkage-root
*> rules: [SR-14.2.2-1]
*> portable: unverified
*>---
      *> ISO §2023:14.2.2 SR1 (cite.py --check 14.2.2 "Data-name-1 shall be defined as a level 01 entry or a level 77 entry in
      *> the linkage section" -> OK 1)): a USING parameter is a level 01 or 77 LINKAGE SECTION entry. WS-X is a
      *> WORKING-STORAGE item, so the header is refused (COBOL0888, kb/Work PB4463) at every edition.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4463US.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-X PIC X.
PROCEDURE DIVISION USING WS-X.
MAIN.
    STOP RUN.
*>--- test
*> id: pb1145-method-header-redefines-formal
*> rules: [SR-14.2.2-1, SR-14.2.2-5, SR-14.2.2-6]
*> portable: unverified
*>---
      *> kb/Work PB1145 - ISO 14.2.2 SR1: "The data description entry for
      *>   data-name-1 shall not contain a BASED clause or a REDEFINES
      *>   clause." The program arm already refused a REDEFINES formal; the
      *>   METHOD arm carried no such check and the program reached the
      *>   backend (CS0103). Both arms now call ONE screen. The method
      *>   below has a REDEFINES formal B and a RETURNING item that is also
      *>   a formal (SR6 - the method arm mis-cited it "SR4").
      *> cite.py --check 14.2.2 "The data description entry for data-name-1
      *>   shall not contain a BASED clause or a REDEFINES clause" -> OK
      *>   14.2.2 1)
      *> cite.py --check 14.2.2 "Data-name-2 shall not be the same as
      *>   data-name-1" -> OK  14.2.2 6)
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1145M INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(3).
       01 B REDEFINES A PIC X(3).
       PROCEDURE DIVISION USING B RETURNING B.
           GOBACK.
       END METHOD M.
       END OBJECT.
       END CLASS PB1145M.
*>--- test
*> id: pb1010-declaratives-outside-method
*> rules: [SR-14.2.2-10]
*> portable: unverified
*>---
      *> kb/Work PB1010 - ISO 14.2.2 SR10 admits the declaratives format
      *> "if and only if" the source element is a function, method or
      *> program definition (or a prototype); SR12/SR13 make an instance
      *> definition's own procedure division the object-oriented format,
      *> which holds method definitions only - so DECLARATIVES written in
      *> the OBJECT paragraph outside any method are refused.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1010NO.
       OBJECT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       END DECLARATIVES.
       END OBJECT.
       END CLASS PB1010NO.
*>--- test
*> id: pb1010_method_declaratives
*> rules: [SR-14.2.2-10]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      >>TURN EC-SIZE CHECKING ON
      *> kb/Work PB1010 -- DECLARATIVES inside a METHOD definition.
      *> ISO 14.2.2 SR10: "Formats 1 and 2 may be specified in a source
      *> element if and only if that source element is a function
      *> definition, a function prototype definition, a method definition,
      *> a program definition, or a program prototype definition" -- so a
      *> method's procedure division may carry a declaratives portion.
      *> 14.9.49.4 GR3 selects over "the USE statements in the source
      *> element" and GR4 a) makes that the element containing the statement
      *> that caused the condition: the METHOD.  Legs: a Format 1 USE on an
      *> object file (the OPEN of a missing file, status 35, GR6 a) then
      *> GR7 b) implicit CONTINUE); a Format 3 USE (EC-SIZE, RESUME AT NEXT
      *> STATEMENT); a Format 4 USE (EXCEPTION OBJECT, RESUME AT a
      *> procedure-name of the method); a sibling method with no
      *> declaratives, whose failing OPEN of the same file runs neither its
      *> sibling's USE ON F nor the invoker's declaratives; and the
      *> invoker's own EC-ALL declarative, which no condition raised inside
      *> a method may select.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1010EX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       END OBJECT.
       END CLASS PB1010EX.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1010C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB1010EX.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1010-no-such-file.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 EN PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. OPENIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 HITS PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       FERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       FERR-P.
           ADD 1 TO HITS
           DISPLAY "  FILE-DECL FS=" FS " HITS=" HITS.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-P.
           ADD 1 TO HITS
           DISPLAY "  EC-DECL " FUNCTION EXCEPTION-STATUS " HITS=" HITS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           OPEN INPUT F
           DISPLAY "AFTER OPEN FS=" FS
           COMPUTE HITS = 50 * 3
           DISPLAY "AFTER COMPUTE"
           GOBACK.
       END METHOD OPENIT.
       METHOD-ID. PLAIN.
       PROCEDURE DIVISION.
           OPEN INPUT F
           DISPLAY "PLAIN FS=" FS.
       END METHOD PLAIN.
       METHOD-ID. THROWER.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE PB1010EX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EOS SECTION.
           USE AFTER EXCEPTION OBJECT PB1010EX.
       EOS-P.
           ADD 1 TO EN
           DISPLAY "  EO-DECL EN=" EN
           RESUME AT AFTER-RAISE.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           INVOKE PB1010EX "NEW" RETURNING X
           RAISE X
           DISPLAY "SKIPPED".
       AFTER-RAISE.
           DISPLAY "AFTER-RAISE EN=" EN
           GOBACK.
       END METHOD THROWER.
       END OBJECT.
       END CLASS PB1010C.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1010M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1010C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE OBJECT REFERENCE PB1010C.
       PROCEDURE DIVISION.
       DECLARATIVES.
       MSZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       MSZ-P.
           DISPLAY "INVOKER DECL " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           INVOKE PB1010C "NEW" RETURNING B
           INVOKE B "OPENIT"
           INVOKE B "PLAIN"
           INVOKE B "THROWER"
           INVOKE B "THROWER"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM PB1010M.
*>--- test
*> id: by-value-formal-class
*> rules: [SR-14.2.2-2]
*> portable: unverified
*>---
      *> ISO 14.2.2 SR2 - a data-name in a BY VALUE phrase of the procedure division header shall
      *> be of class numeric, message-tag, object, or pointer: a PIC X (class alphanumeric) formal
      *> is rejected (COBOL1553).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BVFC-P10UV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(4).
       PROCEDURE DIVISION USING BY VALUE LX.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb1051-method-by-value-formal-alphanumeric
*> rules: [SR-14.2.2-2]
*> portable: unverified
*>---
      *> kb/Work PB1051 -- ISO 14.2.2 SR2 (cite.py --check 14.2.2 "Each data-name-1 specified in a BY
      *> VALUE phrase shall be defined as a data item of class numeric, message-tag, object, or pointer"
      *> -> OK 14.2.2 2)): LX is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1051N5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBVN5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CBVN5.
       01 N PIC S9(4) COMP-5 VALUE 42.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CBVN5 "NEW" RETURNING O.
           INVOKE O "M" USING BY VALUE N.
           STOP RUN.
       END PROGRAM PB1051N5.

       IDENTIFICATION DIVISION.
       CLASS-ID. CBVN5 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(4).
       PROCEDURE DIVISION USING BY VALUE LX.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS CBVN5.
*>--- test
*> id: pb3222-by-value-formal-index
*> rules: [SR-14.2.2-2]
*> portable: unverified
*>---
      *> ISO 14.2.2 SR2 - a data-name in a BY VALUE phrase of the procedure division header shall
      *> be of class numeric, message-tag, object, or pointer. A USAGE INDEX data item is of class
      *> index (8.5.2.1 Table 2), though its storage model is numeric, so it is refused
      *> (COBOL1553) exactly as the argument side refuses an index operand BY VALUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3222-BVFI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX USAGE INDEX.
       PROCEDURE DIVISION USING BY VALUE LX.
       MAIN.
           STOP RUN.
