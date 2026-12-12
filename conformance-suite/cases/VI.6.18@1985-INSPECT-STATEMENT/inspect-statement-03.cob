      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-VI_6_18_3-7
      *> rules: [1985-SR-VI.6.18.3-7]
      *> portable: unverified
      *>---
      *> §1985:VI.6.18.3 SR7 (THE INSPECT STATEMENT). A refusal: the
      *> rule forbids line 11 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0846 there; a compiler that accepts it
      *> fails. Placed from written and run by the confirmation pass
      *> (the redraft of a WEAK or WRONG record, whose filed defect was
      *> fixed; re-run to MATCH with its expectation unchanged,
      *> witnesses-85g) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSP7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X  PIC X(6) VALUE "ABCDAB".
       01  WS-F  PIC XX VALUE "AB".
       01  WS-T1 PIC X VALUE "0".
       01  WS-T2 PIC XX VALUE "00".
       PROCEDURE DIVISION.
       P1.
           INSPECT WS-X REPLACING ALL WS-F BY WS-T1.
           INSPECT WS-X REPLACING ALL "CD" BY SPACE.
           DISPLAY WS-X "|".
           STOP RUN.
      *>--- test
      *> id: pb5425-replacing-function-85
      *> rules: [1985-SR-VI.6.18.3-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5425: the size is static, so the syntax rule asks it.
      *> §1985:VI.6.18.3 SR7: "The size of literal-3 or the data item
      *> referenced by identifier-5 must be equal to the size of
      *> literal-1 or the data item referenced by identifier-3".
      *> UPPER-CASE returns a value the length of argument-1, four:
      *> refused at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5425R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X(8) VALUE "ABCDABCD".
       01  W2 PIC X(2) VALUE "yz".
       01  W3 PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           INSPECT W1 REPLACING ALL 'AB' BY FUNCTION UPPER-CASE (W3).
           DISPLAY W1 "|".
           STOP RUN.
      *>--- test
      *> id: pb5425-replacing-refmod-no-length-85
      *> rules: [1985-SR-VI.6.18.3-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5425: the size is static, so the syntax rule asks it.
      *> §1985:VI.6.18.3 SR7: "The size of literal-3 or the data item
      *> referenced by identifier-5 must be equal to the size of
      *> literal-1 or the data item referenced by identifier-3". W3 (2:)
      *> is the three positions XYZ, so literal-1 'AB' (two) differs:
      *> refused at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5425R0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X(8) VALUE "ABCDABCD".
       01  W2 PIC X(2) VALUE "yz".
       01  W3 PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           INSPECT W1 REPLACING ALL 'AB' BY W3 (2:).
           DISPLAY W1 "|".
           STOP RUN.
      *>--- test
      *> id: pb5425_static_sizes_accepted_85
      *> rules: [1985-SR-VI.6.18.3-7, 1985-SR-VI.6.18.3-8, 1985-SR-VI.6.18.3-9]
      *> accept: [85]
      *>---
      *> kb/Work PB5425: the controls of the six refusals beside it;
      *> each static size equals the one the rule pairs it with.
      *>   'AB' BY W3 (3:)                 YZ, 2 = 2 -> YZCDYZCD
      *>   CHARACTERS BY W3 (4:)           Z, 1     -> ZZZZZZZZ
      *>   'ZA' TO FUNCTION UPPER-CASE (W2) YZ, 2 = 2 -> YYYYYYYY
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5425A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X(8) VALUE "ABCDABCD".
       01  W2 PIC X(2) VALUE "yz".
       01  W3 PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           INSPECT W1 REPLACING ALL "AB" BY W3 (3:).
           DISPLAY W1 "|".
           INSPECT W1 REPLACING CHARACTERS BY W3 (4:).
           DISPLAY W1 "|".
           INSPECT W1 CONVERTING "ZA" TO FUNCTION UPPER-CASE (W2).
           DISPLAY W1 "|".
           EXIT PROGRAM.
       END PROGRAM PB5425A.
      *>--- test
      *> id: 1985-SR-VI_6_18_3-8
      *> rules: [1985-SR-VI.6.18.3-8]
      *> portable: unverified
      *>---
      *> §1985:VI.6.18.3 SR8 (THE INSPECT STATEMENT). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0846 there; a compiler that accepts it
      *> fails. Placed from written and run by the confirmation pass
      *> (the redraft of a WEAK or WRONG record, whose filed defect was
      *> fixed; re-run to MATCH with its expectation unchanged,
      *> witnesses-85g) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSP8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A  PIC X(4) VALUE "ABCD".
       01  WS-R1 PIC X VALUE "X".
       01  WS-R2 PIC XX VALUE "XY".
       PROCEDURE DIVISION.
       P1.
           INSPECT WS-A REPLACING CHARACTERS BY WS-R2.
           DISPLAY WS-A.
           STOP RUN.
      *>--- test
      *> id: pb5425-characters-function-85
      *> rules: [1985-SR-VI.6.18.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5425: the size is static, so the syntax rule asks it.
      *> §1985:VI.6.18.3 SR8: "When the CHARACTERS phrase is used,
      *> literal-3 or the size of the data item referenced by
      *> identifier-5 must be one character in length". UPPER-CASE (W2)
      *> is two positions, not one: refused at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5425R3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X(8) VALUE "ABCDABCD".
       01  W2 PIC X(2) VALUE "yz".
       01  W3 PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           INSPECT W1 REPLACING CHARACTERS BY FUNCTION UPPER-CASE (W2).
           DISPLAY W1 "|".
           STOP RUN.
      *>--- test
      *> id: pb5425-characters-refmod-no-length-85
      *> rules: [1985-SR-VI.6.18.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5425: the size is static, so the syntax rule asks it.
      *> §1985:VI.6.18.3 SR8: "When the CHARACTERS phrase is used,
      *> literal-3 or the size of the data item referenced by
      *> identifier-5 must be one character in length". W3 (2:) is three
      *> positions, not one: refused at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5425R2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X(8) VALUE "ABCDABCD".
       01  W2 PIC X(2) VALUE "yz".
       01  W3 PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           INSPECT W1 REPLACING CHARACTERS BY W3 (2:).
           DISPLAY W1 "|".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_18_3-9
      *> rules: [1985-SR-VI.6.18.3-9]
      *> portable: unverified
      *>---
      *> §1985:VI.6.18.3 SR9 (THE INSPECT STATEMENT). A refusal: the
      *> rule forbids line 11 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0846 there; a compiler that accepts it
      *> fails. Placed from written and run by the confirmation pass
      *> (the redraft of a WEAK or WRONG record, whose filed defect was
      *> fixed; re-run to MATCH with its expectation unchanged,
      *> witnesses-85g) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSP9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W      PIC X(6) VALUE "ABCABC".
       01  W-FROM PIC XX VALUE "AB".
       01  W-TO1  PIC X VALUE "X".
       01  W-TO2  PIC XX VALUE "XY".
       PROCEDURE DIVISION.
       P1.
           INSPECT W CONVERTING W-FROM TO W-TO1.
           DISPLAY W.
           STOP RUN.
      *>--- test
      *> id: pb5425-converting-function-85
      *> rules: [1985-SR-VI.6.18.3-9]
      *> portable: unverified
      *>---
      *> kb/Work PB5425: the size is static, so the syntax rule asks it.
      *> §1985:VI.6.18.3 SR9: "The size of literal-5 or the data item
      *> referenced by identifier-7 must be equal to the size of
      *> literal-4 or the data item referenced by identifier-6".
      *> UPPER-CASE (W1) is eight positions, literal-4 'AB' two: refused
      *> at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5425R5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X(8) VALUE "ABCDABCD".
       01  W2 PIC X(2) VALUE "yz".
       01  W3 PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           INSPECT W1 CONVERTING 'AB' TO FUNCTION UPPER-CASE (W1).
           DISPLAY W1 "|".
           STOP RUN.
      *>--- test
      *> id: pb5425-converting-refmod-no-length-85
      *> rules: [1985-SR-VI.6.18.3-9]
      *> portable: unverified
      *>---
      *> kb/Work PB5425: the size is static, so the syntax rule asks it.
      *> §1985:VI.6.18.3 SR9: "The size of literal-5 or the data item
      *> referenced by identifier-7 must be equal to the size of
      *> literal-4 or the data item referenced by identifier-6". W3 (2:)
      *> is three positions, literal-4 'AB' two: refused at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5425R4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X(8) VALUE "ABCDABCD".
       01  W2 PIC X(2) VALUE "yz".
       01  W3 PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           INSPECT W1 CONVERTING 'AB' TO W3 (2:).
           DISPLAY W1 "|".
           STOP RUN.
