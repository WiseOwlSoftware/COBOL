*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb590-boolean-class-usage-bit
*> rules: [SR-8.8.4.4.3-3]
*> portable: unverified
*>---
      *> ISO 8.8.4.4.3 SR3: "If the alphabet-name-1, ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER,
      *> BOOLEAN, or class-name-1 phrase is specified, identifier-1 shall reference a data-item whose usage
      *> is display or national." A USAGE BIT item is neither, so the BOOLEAN class condition may not be
      *> written over it - the exact twin of SR8's rule for the NUMERIC phrase, which has always rejected a
      *> USAGE BIT operand (COBOL0844) while SR3 had no arm at all until kb/Work PB590.
      *>
      *> SR5 does NOT reach this operand (its category is boolean, not numeric or numeric-edited), which is
      *> why the rule reported here is SR3 and the table applies the category rules before the usage one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB590NG3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BT PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           IF BT IS BOOLEAN
               DISPLAY "BOOL"
           END-IF
           STOP RUN.
*>--- test
*> id: pb590_boolean_class_condition
*> rules: [SR-8.8.4.4.3-3, SR-8.8.4.4.3-5, GR-8.8.4.4.4-2, FMT-8.8.4.4.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 8.8.4.4.2's class-condition general format prints FOURTEEN alternatives and BOOLEAN is one of
      *> them (verified on the PRINTED page - PDF 224 / printed 194: every keyword alternative underlined,
      *> alphabet-name-1 and class-name-1 not, no choice indicator). 8.8.4.4.4 GR3 e) gives it its truth
      *> value: "If BOOLEAN is specified, the condition is true if the content of the data item referenced
      *> by identifier-1 consists entirely of the boolean values '0' and '1'."
      *>
      *> It was UNIMPLEMENTED (kb/Work PB590): the class-condition grammar offered no BOOLEAN alternative,
      *> so the word fell into the relation condition's identifier slot and drew COBOL0901 ("'BOOLEAN' is
      *> a reserved word ... cannot be used as a user-defined word") on conforming source.
      *>
      *> EXPECTED VALUES, FROM THE RULE AND NOT FROM A RUN:
      *>   A - BB holds B"1010", four boolean positions, every one '0' or '1'  => TRUE.
      *>   B - XA is PIC X(4) VALUE "0101". GR3 e) asks about the CONTENT, not the category; 8.8.4.4.3 SR5
      *>       bars only a numeric or numeric-edited operand and SR3 asks only for usage display or
      *>       national, so an alphanumeric item whose four characters are '0'/'1' answers TRUE.
      *>   C - XB is "01X1": position 3 is neither '0' nor '1'                 => FALSE.
      *>   D - the same test with NOT (8.8.4.4.4 GR2, "the truth value is reversed") => TRUE.
      *>   E - the EVALUATE selection subject's own class test (14.9.13.4 GR3 e) names condition-1) is the
      *>       SAME 8.8.4.4 class condition. It used to be parsed by a private second alternative list that
      *>       had no BOOLEAN arm at all; one list, one binder body, so this line answers as line B does.
      *>   F - a SPECIAL-NAMES class-name as an EVALUATE subject's class test (8.8.4.4.4 GR3 f) - the same
      *>       extraction: that private list had no user-defined-word alternative either, so this spelling
      *>       did not parse while the IF spelling did.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB590CLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES. CLASS DIGIT IS "0" THROUGH "9".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BB PIC 1(4) VALUE B"1010".
       01 XA PIC X(4) VALUE "0101".
       01 XB PIC X(4) VALUE "01X1".
       PROCEDURE DIVISION.
       MAIN.
           IF BB IS BOOLEAN DISPLAY "A=T" ELSE DISPLAY "A=F" END-IF
           IF XA IS BOOLEAN DISPLAY "B=T" ELSE DISPLAY "B=F" END-IF
           IF XB IS BOOLEAN DISPLAY "C=T" ELSE DISPLAY "C=F" END-IF
           IF XB IS NOT BOOLEAN DISPLAY "D=T" ELSE DISPLAY "D=F" END-IF
           EVALUATE XA IS BOOLEAN
               WHEN TRUE DISPLAY "E=T"
               WHEN OTHER DISPLAY "E=F"
           END-EVALUATE
           EVALUATE XB IS DIGIT
               WHEN TRUE DISPLAY "F=T"
               WHEN OTHER DISPLAY "F=F"
           END-EVALUATE
           GOBACK.
END PROGRAM PB590CLS.
*>--- test
*> id: class-alphabetic-on-boolean
*> rules: [SR-8.8.4.4.3-4]
*> portable: unverified
*>---
*> ISO 8.8.4.4.3 SR4, as written: "ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER, or class-name-1
*> shall not be specified if the category of the data item referenced by identifier-1 is boolean,
*> numeric, or numeric-edited." W-B is category boolean, so the ALPHABETIC alternative is refused.
*> ⚠ The .err pins SR4's OWN WORDS, not a paraphrase of the boolean third of them: COBOL0844 used
*> to say "shall not be specified for a boolean operand" because the screen tested only that one of
*> the three categories the rule names (kb/Work PB571 — the class-condition table landing broadened
*> it to the rule as written, and this case is the one that pinned the narrow wording).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGNB11.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-B PIC 1(4) VALUE B"0101".
PROCEDURE DIVISION.
MAIN.
    IF W-B IS ALPHABETIC DISPLAY "A".
    STOP RUN.
*>--- test
*> id: pb571-class-alphabetic-on-numeric
*> rules: [SR-8.8.4.4.3-4]
*> portable: unverified
*>---
      *> ISO 8.8.4.4.3 SR4 names THREE categories: "ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER, or
      *> class-name-1 shall not be specified if the category of the data item referenced by identifier-1 is
      *> boolean, numeric, or numeric-edited." Only the BOOLEAN one was screened (its sibling negative is
      *> class-alphabetic-on-boolean), so `IF <numeric item> IS ALPHABETIC` compiled and ran; the rule is
      *> version-invariant, so every edition rejects.
      *>
      *> ⛔ THE ALPHABET-NAME ALTERNATIVE IS NOT IN SR4 and must keep compiling over the same operand -
      *> `IF N9 IS <alphabet-name>` is admitted by 8.8.4.4.3 SR3 alone. 85/pb571_class_condition_one_table's
      *> F line is that complement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB571NG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N9 PIC 9(4) VALUE 12.
       PROCEDURE DIVISION.
       MAIN.
           IF N9 IS ALPHABETIC
               DISPLAY "ALPHA"
           END-IF
           STOP RUN.
*>--- test
*> id: pb590-boolean-class-numeric-operand
*> rules: [SR-8.8.4.4.3-5]
*> portable: unverified
*>---
      *> ISO 8.8.4.4.3 SR5: "BOOLEAN shall not be specified if the category of the data item referenced by
      *> identifier-1 is numeric or numeric-edited." One category short of SR4's list, which also names
      *> boolean - a BOOLEAN class test over a category-boolean item is the ordinary case, and the
      *> 2002/pb590_boolean_class_condition golden pins it.
      *>
      *> Below 2002 the word BOOLEAN is not reserved and this spelling is governed by
      *> pb590-boolean-class-condition-below-2002 instead, which is why this case rejects at 2002 and later.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB590NG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N9 PIC 9(4) VALUE 12.
       PROCEDURE DIVISION.
       MAIN.
           IF N9 IS BOOLEAN
               DISPLAY "BOOL"
           END-IF
           STOP RUN.
*>--- test
*> id: pb225-numeric-content-class-not-numeric
*> rules: [SR-8.8.4.4.3-6]
*> portable: unverified
*>---
      *> ISO 1989:2023 8.8.4.4.3 SR6: "If FARTHEST-FROM-ZERO, IN-ARITHMETIC-RANGE, or NEAREST-TO-ZERO is
      *> specified, identifier-1 shall reference a data item whose category is numeric." The operand here is a
      *> REFERENCE-MODIFIED numeric item, and 8.4.3.3.4 GR6 c) makes that unique data item "class and category
      *> alphanumeric" - the OPERAND's category is asked, never its base item's. COBOL2216 (kb/Work PB225).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB225NOTNUMERIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9(4) VALUE 9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF N1 (1:2) IS FARTHEST-FROM-ZERO DISPLAY "FAR" END-IF
           STOP RUN.
*>--- test
*> id: pb225_float_class_conditions
*> rules: [SR-8.8.4.4.3-6, SR-8.8.4.4.3-7, GR-8.8.4.4.4-3, FMT-8.8.4.4.2]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO 1989:2023 8.8.4.4.2 - the seven COBOL-2014 numeric-content alternatives of the class condition,
      *> each over the operand SR6/SR7 admit (kb/Work PB225). Every expected value is the rule's, not a run's:
      *>   8.8.4.4.4 GR3 h) FLOAT-INFINITY      - positive or negative infinity (ISO/IEC 60559 clause 3)
      *>                 i) FLOAT-NOT-A-NUMBER  - a quiet OR a signaling NaN
      *>                 j) ...-QUIET / k) ...-SIGNALING - the leading significand bit set / clear (60559 6.2.1)
      *>                 g) FARTHEST-FROM-ZERO  - the value farthest from zero the item may contain, either sign
      *>                 m) NEAREST-TO-ZERO     - the nonzero value nearest to zero, either sign
      *>                 l) IN-ARITHMETIC-RANGE - within the intermediate's range (a finite value, here: binary64
      *>                                          is the widest carrier and the intermediate contains it)
      *>                 n) 1. b. NUMERIC over a STANDARD float usage - "true only if ... a finite numeric value"
      *> The values are stored by SET CONTENT (14.9.39 format 15 - the same extremes, Annex D.32) and, for the
      *> binary32 carrier, as raw big-endian IEEE bytes through a REDEFINES window (13.18.60.4 GR19 default
      *> order), so the class test reads the image's own bits. Column letters on each D line, in order:
      *> INF NAN QNAN SNAN FAR NEAR IAR NUM.
      *> DETERMINATION (docs/CONFORMANCE.md is not needed - it is a reading of GR3 g), not an implementor choice):
      *> "whether that value is positive or negative" admits EITHER direction's extreme, so a PIC S9(4) COMP-5
      *> item (13.18.60.4 GR12: -32768..32767) is FARTHEST-FROM-ZERO at both ends (C5-NEG / C5-POS).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB225FLOATCLASS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D   USAGE FLOAT-BINARY-64.
       01 W4  PIC X(4).
       01 S   REDEFINES W4 USAGE FLOAT-BINARY-32.
       01 N   PIC S9(3)V99.
       01 U   PIC 9(2).
       01 C5  PIC S9(4) COMP-5.
       01 R   PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1.5 TO D
           PERFORM SHOW-D
           SET CONTENT OF D TO FLOAT-INFINITY SIGN NEGATIVE
           PERFORM SHOW-D
           SET CONTENT OF D TO FLOAT-NOT-A-NUMBER
           PERFORM SHOW-D
           SET CONTENT OF D TO FLOAT-NOT-A-NUMBER-SIGNALING
           PERFORM SHOW-D
           SET CONTENT OF D TO FARTHEST-FROM-ZERO SIGN NEGATIVE
           PERFORM SHOW-D
           SET CONTENT OF D TO NEAREST-TO-ZERO
           PERFORM SHOW-D
           MOVE 0 TO D
           PERFORM SHOW-D
      *> binary32 through the window: signaling NaN, quiet NaN, -infinity, largest finite, least subnormal.
           MOVE X"7F800001" TO W4
           PERFORM SHOW-S
           MOVE X"7FC00000" TO W4
           PERFORM SHOW-S
           MOVE X"FF800000" TO W4
           PERFORM SHOW-S
           MOVE X"7F7FFFFF" TO W4
           PERFORM SHOW-S
           MOVE X"80000001" TO W4
           PERFORM SHOW-S
      *> Fixed point: the PICTURE's own extremes (S9(3)V99: +-999.99, nearest +-0.01).
           MOVE -999.99 TO N
           IF N IS FARTHEST-FROM-ZERO DISPLAY "N-FAR-NEG=Y" ELSE DISPLAY "N-FAR-NEG=N" END-IF
           MOVE 999.99 TO N
           IF N IS FARTHEST-FROM-ZERO DISPLAY "N-FAR-POS=Y" ELSE DISPLAY "N-FAR-POS=N" END-IF
           MOVE 999.98 TO N
           IF N IS NOT FARTHEST-FROM-ZERO DISPLAY "N-NOT-FAR=Y" ELSE DISPLAY "N-NOT-FAR=N" END-IF
           MOVE -0.01 TO N
           IF N IS NEAREST-TO-ZERO DISPLAY "N-NEAR-NEG=Y" ELSE DISPLAY "N-NEAR-NEG=N" END-IF
           MOVE 0 TO N
           IF N IS NEAREST-TO-ZERO DISPLAY "N-NEAR-ZERO=Y" ELSE DISPLAY "N-NEAR-ZERO=N" END-IF
           IF N IS IN-ARITHMETIC-RANGE DISPLAY "N-IAR=Y" ELSE DISPLAY "N-IAR=N" END-IF
           MOVE 99 TO U
           IF U IS FARTHEST-FROM-ZERO DISPLAY "U-FAR=Y" ELSE DISPLAY "U-FAR=N" END-IF
           MOVE 1 TO U
           IF U IS NEAREST-TO-ZERO DISPLAY "U-NEAR=Y" ELSE DISPLAY "U-NEAR=N" END-IF
      *> A two's-complement container (CONFORMANCE.md DOC-A.1-208 for COMP-5): both ends are extremes; 9999 (the PICTURE's) is not.
           SET CONTENT OF C5 TO FARTHEST-FROM-ZERO SIGN NEGATIVE
           IF C5 IS FARTHEST-FROM-ZERO DISPLAY "C5-NEG=Y" ELSE DISPLAY "C5-NEG=N" END-IF
           SET CONTENT OF C5 TO FARTHEST-FROM-ZERO SIGN POSITIVE
           IF C5 IS FARTHEST-FROM-ZERO DISPLAY "C5-POS=Y" ELSE DISPLAY "C5-POS=N" END-IF
           MOVE 9999 TO C5
           IF C5 IS FARTHEST-FROM-ZERO DISPLAY "C5-9999=Y" ELSE DISPLAY "C5-9999=N" END-IF
           GOBACK.
       SHOW-D.
           MOVE "NNNNNNNN" TO R
           IF D IS FLOAT-INFINITY MOVE "Y" TO R (1:1) END-IF
           IF D IS FLOAT-NOT-A-NUMBER MOVE "Y" TO R (2:1) END-IF
           IF D IS FLOAT-NOT-A-NUMBER-QUIET MOVE "Y" TO R (3:1) END-IF
           IF D IS FLOAT-NOT-A-NUMBER-SIGNALING MOVE "Y" TO R (4:1) END-IF
           IF D IS FARTHEST-FROM-ZERO MOVE "Y" TO R (5:1) END-IF
           IF D IS NEAREST-TO-ZERO MOVE "Y" TO R (6:1) END-IF
           IF D IS IN-ARITHMETIC-RANGE MOVE "Y" TO R (7:1) END-IF
           IF D IS NUMERIC MOVE "Y" TO R (8:1) END-IF
           DISPLAY "D=" R.
       SHOW-S.
           MOVE "NNNNNNNN" TO R
           IF S IS FLOAT-INFINITY MOVE "Y" TO R (1:1) END-IF
           IF S IS FLOAT-NOT-A-NUMBER MOVE "Y" TO R (2:1) END-IF
           IF S IS FLOAT-NOT-A-NUMBER-QUIET MOVE "Y" TO R (3:1) END-IF
           IF S IS NOT FLOAT-NOT-A-NUMBER-SIGNALING
               CONTINUE
           ELSE
               MOVE "Y" TO R (4:1)
           END-IF
           IF S IS FARTHEST-FROM-ZERO MOVE "Y" TO R (5:1) END-IF
           IF S IS NEAREST-TO-ZERO MOVE "Y" TO R (6:1) END-IF
           IF S IS IN-ARITHMETIC-RANGE MOVE "Y" TO R (7:1) END-IF
           IF S IS NUMERIC MOVE "Y" TO R (8:1) END-IF
           DISPLAY "S=" R.
END PROGRAM PB225FLOATCLASS.
*>--- test
*> id: pb225-float-class-not-standard-float
*> rules: [SR-8.8.4.4.3-7]
*> portable: unverified
*>---
      *> ISO 1989:2023 8.8.4.4.3 SR7: "If the FLOAT-INFINITY, FLOAT-NOT-A-NUMBER, FLOAT-NOT-A-NUMBER-QUIET, or
      *> FLOAT-NOT-A-NUMBER-SIGNALING phrase is specified, identifier-1 shall reference a data item described with
      *> a standard floating-point usage." FLOAT-LONG is floating-point but not STANDARD floating-point (3.166 /
      *> 3.167 name only FLOAT-BINARY-32/-64/-128 and FLOAT-DECIMAL-16/-34) - the same line the SET format 15 twin
      *> draws (14.9.39.3 SR32, COBOL1940). COBOL2215 (kb/Work PB225). Declared FLOAT-BINARY-64 the
      *> condition is legal - see 2014/pb225_float_class_conditions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB225NOTSTDFLOAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F1 USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF F1 IS FLOAT-INFINITY DISPLAY "INF" END-IF
           STOP RUN.
*>--- test
*> id: class-numeric-on-bit
*> rules: [SR-8.8.4.4.3-8]
*> portable: unverified
*>---
*> ISO 8.8.4.4.3 SR8: NUMERIC requires an operand whose usage is display or national or whose
*> category is numeric - a USAGE BIT boolean is none of these.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGNB10.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-BIT PIC 1(4) USAGE BIT VALUE B"0101".
PROCEDURE DIVISION.
MAIN.
    IF W-BIT IS NUMERIC DISPLAY "N".
    STOP RUN.
