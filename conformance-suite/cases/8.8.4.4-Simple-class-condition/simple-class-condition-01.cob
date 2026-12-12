      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4305-class-condition-alphabet-name-at-85
      *> rules: [GR-8.8.4.4.4-3]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - the edition half of
      *>   pb4305_class_condition_alphabet_name_2002. The class
      *>   condition with an alphabet-name is a 2002 introduction (2002
      *>   Annex F.2 item 16). Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305NAN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET MYA IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           IF S IS MYA DISPLAY "YES" END-IF
           STOP RUN.
      *>--- test
      *> id: pb4305_class_condition_alphabet_name_2002
      *> rules: [GR-8.8.4.4.4-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - 8.8.4.4.4 GR3 a): an alphabet-name class
      *>   condition is true when each character of the operand is in
      *>   the coded character set the alphabet names (2002 Annex F.2
      *>   item 16 introduces it). MYA is STANDARD-1; "ABC" is in it.
      *>   Expected: "YES". It fails if the condition is refused or
      *>   answers false.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305AN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET MYA IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           IF S IS MYA DISPLAY "YES" ELSE DISPLAY "NO" END-IF
           GOBACK.
       END PROGRAM PB4305AN.
      *>--- test
      *> id: pb823_refmod_class_numeric
      *> rules: [GR-8.8.4.4.4-3]
      *> accept: [85]
      *>---
      *> ISO 1989:2023 8.4.3.3.4 GR6 c): a reference-modified numeric item is "considered class and category
      *> alphanumeric" (national when its usage is national), so 8.8.4.4.4 GR3 n) 2. governs its NUMERIC class
      *> test - true only if the content "consists entirely of the characters 0, 1, 2, 3, ..., 9", with NO
      *> operational sign admitted. S PIC S9(4) VALUE -1234 is stored as the over-punched image 123M (the default
      *> ibm sign encoding, 13.18.52.4 GR5 b), so:
      *>   S (1:4)       NUMERIC -> NO   (n) 2.: 'M' is not a digit)
      *>   S             NUMERIC -> YES  (n) 1. a.: the operational sign agrees with the data description)
      *>   TS (1) (1:4)  NUMERIC -> NO   (the same slice through a subscript)
      *>   S (1:3)       NUMERIC -> YES  ("123" - all digits)
      *>   S (1:3)       ALPHABETIC is LEGAL (SR4 names the OPERAND's category, alphanumeric here) -> NO
      *> kb/Work PB823: the renderer asked the ITEM's picture (numeric, signed) about the slice and answered YES.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB823REFMODNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC S9(4) VALUE -1234.
       01 T.
          05 TS PIC S9(4) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -1234 TO TS (1)
           IF S (1:4) IS NUMERIC DISPLAY "REFMOD-NUM=Y"
           ELSE DISPLAY "REFMOD-NUM=N" END-IF
           IF S IS NUMERIC DISPLAY "WHOLE-NUM=Y"
           ELSE DISPLAY "WHOLE-NUM=N" END-IF
           IF TS (1) (1:4) IS NUMERIC DISPLAY "SUB-REFMOD-NUM=Y"
           ELSE DISPLAY "SUB-REFMOD-NUM=N" END-IF
           IF S (1:3) IS NUMERIC DISPLAY "DIGITS-NUM=Y"
           ELSE DISPLAY "DIGITS-NUM=N" END-IF
           IF S (1:3) IS ALPHABETIC DISPLAY "DIGITS-ALPHA=Y"
           ELSE DISPLAY "DIGITS-ALPHA=N" END-IF
           EXIT PROGRAM.
       END PROGRAM PB823REFMODNUM.
      *>--- test
      *> id: pb148-display-index-item
      *> rules: [SR-8.8.4.4.3-1, GR-13.18.60.4-10]
      *> portable: unverified
      *>---
      *> ISO 13.18.60.3 SR10's closed list: an index DATA item may be
      *> referenced only in SEARCH/SET, a relation condition, an
      *> intrinsic/method argument, or a USING phrase - DISPLAY is not
      *> among them. It previously printed an EMPTY zero-digit image
      *> (kb/Work PB148 - the R16/0809 family's unswept third arm).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB148N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY IX
           STOP RUN.
      *>--- test
      *> id: pb571_class_condition_one_table
      *> rules: [SR-8.8.4.4.3-4, SR-8.8.4.4.3-8, FMT-8.8.4.4.2]
      *> accept: [85]
      *>---
      *> kb/Work PB6904 (review R1-4): the native character set is
      *> "The implementor-defined character set" (§1985:III.2 p179),
      *> and a CLASS THRU phrase names "the contiguous characters in
      *> the native character set" between its two literals
      *> (§1985:VI.4.5.4 GR10), so only those two end characters are
      *> in the class for certain and no character is outside it for
      *> certain. The class tests here read only end characters.
      *> The class condition's ONE alternative table (ISO 8.8.4.4.2) and its 8.8.4.4.3 operand rules, at the
      *> edition where the class condition, the SPECIAL-NAMES CLASS clause and the ALPHABET clause all
      *> already exist. Every line here is legal COBOL-85 and every line must be ADMITTED - the rejections
      *> the same table now enforces are the negative cases (pb571-class-condition-index-operand,
      *> pb590-boolean-class-numeric-operand, pb590-boolean-class-usage-bit).
      *>
      *> The EVALUATE lines are the point (kb/Work PB590). 14.9.13.4 GR3 e) makes an EVALUATE selection
      *> subject's class test the SAME 8.8.4.4 class condition as the IF spelling, and it used to be parsed
      *> by a private second alternative list that offered ALPHANUMERIC - which 8.8.4.4.2 does not print at
      *> all - and omitted class-name-1 and alphabet-name-1. So `EVALUATE X IS DIGIT` did not parse while
      *> `IF X IS DIGIT` did, over the same declaration. One list, one binder body, and the two spellings
      *> can no longer mean different things.
      *>
      *> EXPECTED VALUES, FROM 8.8.4.4.4 GR3:
      *>   A - GR3 n) 1. a: N9 is category numeric, usage display, content "0012", sign absent and the
      *>       description unsigned                                                             => TRUE
      *>   B - GR3 b) 2.: XA is "AB  ", uppercase letters and space, no locale in effect         => TRUE
      *>   C - GR3 f) with NOT: DIGIT is "0" THROUGH "9"; XD "0099" holds only its end characters => FALSE
      *>   D - GR3 f) over XD "0099", every character an end of the range in DIGIT               => TRUE
      *>   E - the EVALUATE spelling of D                                                        => TRUE
      *> The alphabet-name-1 alternative (GR3 a)) is not tested here: a class condition that tests an
      *> alphabet-name is a COBOL-2002 relaxation (2002 Annex F.2 item 16, kb/Work PB4305), witnessed by
      *> pb4305_class_condition_alphabet_name_2002 and refused at 85 by pb4305-class-condition-alphabet-name-at-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB571TBL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPHA IS STANDARD-1
           CLASS DIGIT IS "0" THROUGH "9".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N9 PIC 9(4) VALUE 12.
       01 XA PIC X(4) VALUE "AB".
       01 XD PIC X(4) VALUE "0099".
       PROCEDURE DIVISION.
       MAIN.
           IF N9 IS NUMERIC DISPLAY "A=T" ELSE DISPLAY "A=F" END-IF
           IF XA IS ALPHABETIC DISPLAY "B=T" ELSE DISPLAY "B=F" END-IF
           IF XD IS NOT DIGIT DISPLAY "C=T" ELSE DISPLAY "C=F" END-IF
           IF XD IS DIGIT DISPLAY "D=T" ELSE DISPLAY "D=F" END-IF
           EVALUATE XD IS DIGIT
               WHEN TRUE DISPLAY "E=T"
               WHEN OTHER DISPLAY "E=F"
           END-EVALUATE
           EXIT PROGRAM.
       END PROGRAM PB571TBL.
      *>--- test
      *> id: pb5122-numeric-alphabetic-item-at-85
      *> rules: [SR-8.8.4.4.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5122 - the edition half of pb5122_numeric_test_operands_2002. §1985:VI.6.3.1.2: "The NUMERIC test cannot be used with an item
      *> whose data description describes the item as alphabetic".
      *> Expected: COBOL6917 at 85; from 2002 the program compiles (§2023:8.8.4.4.3 SR8).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5122NA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AL PIC AAA VALUE "ABC".
       PROCEDURE DIVISION.
       P1.
           IF AL IS NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
      *>--- test
      *> id: pb5122-numeric-comp-item-at-85
      *> rules: [SR-8.8.4.4.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5122 - the edition half of pb5122_numeric_test_operands_2002. §1985:VI.6.3.1.2: "Identifier-1 must reference a data item whose
      *> usage is explicitly or implicitly DISPLAY".
      *> Expected: COBOL6918 at 85; from 2002 the program compiles (§2023:8.8.4.4.3 SR8).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5122NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CP PIC 999 COMP VALUE 123.
       PROCEDURE DIVISION.
       P1.
           IF CP IS NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
      *>--- test
      *> id: pb5122-numeric-signed-group-alias-at-85
      *> rules: [SR-8.8.4.4.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5120 review R1-1 - pb5122-numeric-signed-group-at-85 through a level-66
      *> alias without THROUGH. §1985:VI.5.11.4 GR2: "When data-name-3 is not specified, all of
      *> the data attributes of data-name-2 become the data attributes for data-name-1", so
      *> GS-ALIAS is described as the group GS. §1985:VI.6.3.1.2 bars the NUMERIC test on "a
      *> group item composed of elementary items whose data description indicates the presence
      *> of operational sign(s)". It fails if the bar reads the alias's own entry (which has no
      *> subordinates) instead of the attributes it takes from GS: the program then compiles.
      *> Expected: COBOL6917 at 85; from 2002 it compiles (pb5122_numeric_alias_operands_2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5122RA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  GS.
               10  S1 PIC S99 VALUE 12.
               10  S2 PIC XX VALUE "12".
       66  GS-ALIAS RENAMES GS.
       PROCEDURE DIVISION.
       P1.
           IF GS-ALIAS IS NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
      *>--- test
      *> id: pb5122-numeric-signed-group-at-85
      *> rules: [SR-8.8.4.4.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5122 - the edition half of pb5122_numeric_test_operands_2002. §1985:VI.6.3.1.2 bars the NUMERIC test on "a group item composed
      *> of elementary items whose data description indicates the presence of operational sign(s)".
      *> Expected: COBOL6917 at 85; from 2002 the program compiles (§2023:8.8.4.4.3 SR8).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5122NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GS.
           05  S1 PIC S99 VALUE 12.
           05  S2 PIC XX VALUE "12".
       PROCEDURE DIVISION.
       P1.
           IF GS IS NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
      *>--- test
      *> id: pb5122-numeric-signed-group-thru-alias-at-85
      *> rules: [SR-8.8.4.4.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5120 review R1-1 - pb5122-numeric-signed-group-at-85 through a level-66
      *> alias with THROUGH. §1985:VI.5.11.4 GR1: "When data-name-3 is specified, data-name-1 is
      *> a group item which includes all elementary items starting with data-name-2", so
      *> S-THRU is a group item holding the signed S1. §1985:VI.6.3.1.2 bars the NUMERIC test on
      *> "a group item composed of elementary items whose data description indicates the
      *> presence of operational sign(s)". It fails if the bar asks only for an entry with
      *> subordinates, which a THROUGH alias does not have: the program then compiles.
      *> Expected: COBOL6917 at 85; from 2002 it compiles (pb5122_numeric_alias_operands_2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5122RH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  S1 PIC S99 VALUE 12.
           05  S2 PIC XX VALUE "12".
       66  S-THRU RENAMES S1 THRU S2.
       PROCEDURE DIVISION.
       P1.
           IF S-THRU IS NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
      *>--- test
      *> id: pb5122_numeric_alias_operands_2002
      *> rules: [SR-8.8.4.4.3-8]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5120 review R1-1 - the positive half of the two alias refusals at 85
      *> (pb5122-numeric-signed-group-alias-at-85, pb5122-numeric-signed-group-thru-alias-at-85).
      *> §2023:8.8.4.4.3 SR8: "If the NUMERIC phrase is specified, identifier-1 shall reference
      *> a data item whose usage is display or national or whose category is numeric." Both
      *> aliases are groups of usage display (§2023:13.18.45.4 GR1 gives GS-ALIAS the
      *> attributes of GS; GR2 makes S-THRU "an alphanumeric group item"), so both are tested
      *> as their content, the same four characters as GS: S1 holds 12 with its sign embedded
      *> in its last character, so the content is not all digits and each test is false (F).
      *> It fails if either alias is refused from 2002 or tests true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5122RU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  GS.
               10  S1 PIC S99 VALUE 12.
               10  S2 PIC XX VALUE "12".
       66  GS-ALIAS RENAMES GS.
       66  S-THRU RENAMES S1 THRU S2.
       PROCEDURE DIVISION.
       P1.
           IF GS-ALIAS IS NUMERIC DISPLAY "GA T" ELSE DISPLAY "GA F".
           IF S-THRU IS NUMERIC DISPLAY "ST T" ELSE DISPLAY "ST F".
           GOBACK.
       END PROGRAM PB5122RU.
      *>--- test
      *> id: pb5122_numeric_test_operands_2002
      *> rules: [SR-8.8.4.4.3-8]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5122 - the NUMERIC test over the three operands COBOL-85 barred. §2023:8.8.4.4.3 SR8 (the 2002
      *> text's SR2 the same): "If the NUMERIC phrase is specified, identifier-1 shall reference a data item whose
      *> usage is display or national or whose category is numeric." An alphabetic item (AL "ABC", not numeric: F),
      *> a group of a signed item and an alphanumeric one (GS, tested as its alphanumeric content: S1 holds 12 with
      *> an embedded sign in its last character, so the content is not all digits: F), and a USAGE COMP numeric
      *> item (CP 123, valid numeric content: T).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5122NT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AL PIC AAA VALUE "ABC".
       01  GS.
           05  S1 PIC S99 VALUE 12.
           05  S2 PIC XX VALUE "12".
       01  CP PIC 999 COMP VALUE 123.
       PROCEDURE DIVISION.
       P1.
           IF AL IS NUMERIC DISPLAY "AL T" ELSE DISPLAY "AL F".
           IF GS IS NUMERIC DISPLAY "GS T" ELSE DISPLAY "GS F".
           IF CP IS NUMERIC DISPLAY "CP T" ELSE DISPLAY "CP F".
           GOBACK.
       END PROGRAM PB5122NT.
