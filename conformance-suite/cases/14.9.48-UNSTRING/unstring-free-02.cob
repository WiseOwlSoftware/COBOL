*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb664-unstring-sender-pointer
*> rules: [SR-14.9.48.3-2]
*> portable: unverified
*>---
      *> The UNSTRING half of kb/Work PB664's sweep.  ISO 14.9.48.3 SR2: "Identifier-1, identifier-2,
      *> identifier-3, and identifier-5 shall reference data items of category alphanumeric or national."
      *> A data-pointer item is category data-pointer (ISO 13.18.60.4 GR22/GR23 put it in class pointer), so
      *> neither the sender nor a DELIMITED BY operand may be one.
      *> The screen was written as a list of the categories it REFUSED - numeric, numeric-edited, boolean and
      *> the two edited forms - so the four pointer/object categories passed as if admitted: measured before the
      *> fix, `UNSTRING P DELIMITED BY " " INTO B` stored "Cobo".  It is now the rule's own shape, a whitelist.
      *> USAGE POINTER is a COBOL-2002 introduction, so 85 rejects the DECLARATION instead and is not claimed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB664NEGV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P   USAGE POINTER.
       01 TGT PIC X(4).
       01 B66 PIC X(4).
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF TGT
           UNSTRING P DELIMITED BY " " INTO B66
           DISPLAY "B66=[" B66 "]"
           STOP RUN.
*>--- test
*> id: pb88-unstring-sender-numeric
*> rules: [SR-14.9.48.3-2, SR-14.9.48.3-10]
*> portable: unverified
*>---
      *> ISO 14.9.48.3 SR2: identifier-1 (the sender) "shall reference data items of category alphanumeric or
      *> national" - a numeric item, usage DISPLAY or not, is neither. kb/Work PB88: COBOL1651 at bind (the
      *> program compiled and died at the UNSTRING before).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NUNSSND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(6) VALUE 123456.
       01 R PIC X(3).
       PROCEDURE DIVISION.
           UNSTRING N DELIMITED BY "3" INTO R.
           STOP RUN.
*>--- test
*> id: pb980-unstring-national-mix
*> rules: [SR-14.9.48.3-3]
*> portable: unverified
*>---
      *> kb/Work PB980. ISO 14.9.48.3 SR3: "If any of identifier-1, identifier-2, identifier-3,
      *> identifier-4, identifier-5, literal-1, or literal-2 are of category national, then all shall be
      *> of category national." The sender S and the delimiter are alphanumeric and the receiver NR is
      *> national; before the fix this compiled clean and ran (NR=[AB ]).
      *> Category national (PICTURE N) is a COBOL-2002 introduction, so 85 rejects the DECLARATION
      *> instead and is not claimed here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB980NEGU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S   PIC X(4) VALUE "AB,7".
       01 NR  PIC N(3).
       PROCEDURE DIVISION.
           UNSTRING S DELIMITED BY "," INTO NR
           DISPLAY "NR=[" NR "]"
           STOP RUN.
*>--- test
*> id: pb979_unstring_any_length_national
*> rules: [SR-14.9.48.3-3, GR-14.9.48.4-4, GR-14.9.48.4-8, GR-14.9.48.4-11]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB979 + PB980 - UNSTRING into the receivers whose size exists only at run time, and the
      *> all-national rule's conforming shape. ISO 14.9.48.4 GR11 b): without DELIMITED BY "the number
      *> of characters examined is equal to the size of the current receiving area"; an ANY LENGTH item
      *> is n repetitions of its PICTURE symbol, "where n is the length of the corresponding argument"
      *> (13.18.2.4 GR1 b). Before the fix 14.9.48.4 GR11 b) examined ONE character here and
      *> `UNSTRING S2 INTO L` over "WXYZ" stored "W". Every value is derived from the rules:
      *>
      *> NAT  NS = N"AB,12,,XYZ" DELIMITED BY N"," INTO NR1 NN NN2 NR2 DELIMITER IN ND. Every operand
      *>      SR3 names is national - the two numeric receivers are USAGE NATIONAL, which SR4 pairs with
      *>      the national operands (DETERMINATION D-UN3). NR1 "AB ", NN "12" -> 012, NN2 meets two
      *>      contiguous delimiters: GR8 zero-fills it -> 000, NR2 "XYZ ", and ND's delimiting condition
      *>      is the end of the sender, so GR11 d) space-fills it.
      *> DLM  in the contained program L is a 6-character argument and L2 a 4-character one; S =
      *>      "PQ,RSTUVW" DELIMITED BY "," INTO L2 DELIMITER IN L COUNT IN C -> L2 "PQ  ", L ",     ",
      *>      C 02 (GR11 e counts the examined characters, excluding the delimiter).
      *> SIZE UNSTRING S INTO L2 L - L2 examines its 4 positions ("PQ,R"), L its 6 of the 5 left
      *>      ("STUVW") -> L2 "PQ,R", L "STUVW ". The caller's arguments show the same content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB979ANYLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NS  PIC N(10) VALUE N"AB,12,,XYZ".
       01 NR1 PIC N(3).
       01 NN  PIC 9(3) USAGE NATIONAL.
       01 NN2 PIC 9(3) USAGE NATIONAL VALUE 999.
       01 NR2 PIC N(4).
       01 ND  PIC N(1) VALUE N"*".
       01 X6  PIC X(6) VALUE "ABCDEF".
       01 X4  PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
           UNSTRING NS DELIMITED BY N"," INTO NR1 NN NN2
               NR2 DELIMITER IN ND
           DISPLAY "NAT  [" NR1 "] " NN " " NN2 " [" NR2 "] [" ND "]"
           CALL "PB979ANYLENT" USING X6 X4
           DISPLAY "ARGS [" X6 "] [" X4 "]"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB979ANYLENT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S  PIC X(9) VALUE "PQ,RSTUVW".
       01 C  PIC 99.
       LINKAGE SECTION.
       01 L  PIC X ANY LENGTH.
       01 L2 PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L L2.
           UNSTRING S DELIMITED BY "," INTO L2 DELIMITER IN L
               COUNT IN C
           DISPLAY "DLM  [" L2 "] [" L "] " C
           UNSTRING S INTO L2 L
           DISPLAY "SIZE [" L2 "] [" L "]"
           GOBACK.
       END PROGRAM PB979ANYLENT.
       END PROGRAM PB979ANYLEN.
*>--- test
*> id: pb1182_constant_name_literal_positions
*> rules: [SR-14.9.48.3-8]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 13.10.3 SR2 and 14.9.48.3 SR8 (kb/Work PB1182): "Except in a compiler directive, constant-name-1 may be
      *> used anywhere that a format specifies a literal of the class and category of constant-name-1." STRING's
      *> literal-1 and literal-2 and UNSTRING's literal-1 and literal-2 are such positions, so a constant-name stands
      *> there exactly as the literal it names. UNSTRING's identifier-1 is NOT: 14.9.48.3 SR8 makes "the data item
      *> referenced by identifier-1" the sending operand, so a constant-name is refused there (the negative is
      *> StringUnstringOperandScreenTests). This golden is the positive control - the literal positions keep working.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES - NOT FROM A RUN:
      *>   1) STRING K DELIMITED BY KD with K = "XY,ZW" and KD = ",": the content up to the delimiter -> "XY".
      *>   2) UNSTRING "AB,CD" DELIMITED BY KD INTO R1 R2: the constant is literal-1 -> AB / CD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1182K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS "XY,ZW".
       01 KD CONSTANT AS ",".
       01 OUT1 PIC X(8) VALUE SPACES.
       01 S PIC X(8) VALUE "AB,CD".
       01 R1 PIC X(4).
       01 R2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           STRING K DELIMITED BY KD INTO OUT1.
           DISPLAY "1=[" OUT1 "]".
           UNSTRING S DELIMITED BY KD INTO R1 R2.
           DISPLAY "2=[" R1 "][" R2 "]".
           GOBACK.
END PROGRAM PB1182K.
