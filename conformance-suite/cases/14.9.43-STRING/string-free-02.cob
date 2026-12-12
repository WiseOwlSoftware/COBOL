*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3665-string-length-function-sender
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
*> kb/Work PB3665 - FUNCTION LENGTH of a fixed-size item is an integer function (15.2 5)) that the compiler
*> folds to a numeric value at bind. It is refused as the FUNCTION it is, not as "a numeric literal": 8.4.3.2.1
*> "A function-identifier references the unique data item that results from the evaluation of a function", and
*> ISO 14.9.43.3 SR1 requires every identifier except identifier-4 to be described as usage display or
*> national, which 15.2 states for no numeric or integer function. The fold and the call answer alike.
*> Unchanged at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3665SL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G-A PIC X(3).
          05 G-B PIC X(4).
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           STRING FUNCTION LENGTH(G) DELIMITED BY SIZE INTO R
           STOP RUN.
*>--- test
*> id: pb3665-string-numeric-function-sender
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
*> kb/Work PB3665 - a NUMERIC function (15.2 4)), as opposed to an integer one (5)), is refused the same way:
*> "A numeric function has an operational sign" and states no usage, so FUNCTION NUMVAL is not described as
*> usage display or national (ISO 14.9.43.3 SR1). Unchanged at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3665SN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(4) VALUE "12  ".
       01 R PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           STRING FUNCTION NUMVAL(T) DELIMITED BY SIZE INTO R
           STOP RUN.
*>--- test
*> id: pb5922-string-function-usage-2002
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
*> kb/Work PB5922 - a diagnostic at --std 2002 cites the rule of 2002. STRING refuses an integer function-identifier because the
*> function-type rule gives an integer function no usage: §2002:15.1 GR5: "An integer function has an operational sign and no digits to the right of the decimal point."
*>   cite.py: OK  §2002:15.1 GR5
*> The COBOL1626 message names the function-type rule of 2002 (and the numeric-function and index-function items beside it),
*> never the 2023 number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922S02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 R PIC X(4).
       01 K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           STRING FUNCTION INTEGER(N) DELIMITED BY SIZE INTO R
           STOP RUN.
*>--- test
*> id: pb5922-string-function-usage-2014
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
*> kb/Work PB5922 - a diagnostic at --std 2014 cites the rule of 2014. STRING refuses an integer function-identifier because the
*> function-type rule gives an integer function no usage: §2014:15.2 item 5: "An integer function has an operational sign and no digits to the right of the decimal point."
*>   cite.py: OK  §2014:15.2 item 5
*> The COBOL1626 message names the function-type rule of 2014 (and the numeric-function and index-function items beside it),
*> never the 2023 number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922S14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 R PIC X(4).
       01 K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           STRING FUNCTION INTEGER(N) DELIMITED BY SIZE INTO R
           STOP RUN.
*>--- test
*> id: pb664-string-national-mix
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
      *> ISO 14.9.43.3 SR1, SECOND SENTENCE: "If any one of literal-1, literal-2, identifier-1, identifier-2,
      *> or identifier-3 is of class national, then all shall be of class national."  It names five operands
      *> and was enforced at none of them (kb/Work PB664), so this program compiled clean and transcoded a
      *> national sender into an alphanumeric receiver without a word.
      *> The class comes from the ONE 8.5.2.1 Table-2 reader, so a FIGURATIVE operand can never be the
      *> mismatch: 8.3.3.6.4 GR1 makes it "a national character value" in a context requiring national
      *> characters and an alphanumeric one otherwise.
      *> Class national (PICTURE N / USAGE NATIONAL) is a COBOL-2002 introduction, so 85 rejects the
      *> DECLARATION instead and is not claimed here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB664NEGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NN PIC N(2) VALUE N"AB".
       01 XX PIC X(8).
       PROCEDURE DIVISION.
           MOVE SPACES TO XX
           STRING NN DELIMITED BY SIZE INTO XX
           DISPLAY "XX=[" XX "]"
           STOP RUN.
*>--- test
*> id: pb664-string-numeric-literal
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
      *> ISO 14.9.43.3 SR1, FIRST HALF: "All literals shall be described as alphanumeric, boolean, or national
      *> literals".  A numeric literal is none of the three, in literal-1 or in literal-2 - the DELIMITED BY
      *> position this program uses, so the two halves of the sentence are witnessed apart.
      *> Before kb/Work PB664 the literal half was unenforced and `STRING SRC DELIMITED BY 5 INTO A` simply
      *> never matched a delimiter.  The rule is COBOL-85 and unchanged since, so every edition rejects.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB664NEGL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(8) VALUE "AB CD EF".
       01 A66 PIC X(40).
       PROCEDURE DIVISION.
           MOVE SPACES TO A66
           STRING SRC DELIMITED BY 5 INTO A66
           DISPLAY "A66=[" A66 "]"
           STOP RUN.
*>--- test
*> id: pb664-string-sender-pointer
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
      *> kb/Work PB664's OWN repro, one statement over from the MOVE the note was filed for.
      *> ISO 14.9.43.3 SR1 - identifier-1 shall be "described implicitly or explicitly as usage display or
      *> national"; a data-pointer item is neither, and ISO 13.18.60.3 SR9 lists the contexts a data-pointer
      *> "may be referenced explicitly" in - a CALL, INITIALIZE, INVOKE or SET statement, a relation condition,
      *> a procedure division header, an inline method invocation's argument list, a function-identifier
      *> argument, an ALLOCATE RETURNING phrase or a FREE statement.  STRING is not among them.
      *> Measured before the fix: this program compiled clean and stored "WiseOwl.Cobol.Runtime.CellPointer" - the
      *> CLR carrier's type name - into A66, through OperandText's sending-image fall-through.
      *> USAGE POINTER is a COBOL-2002 introduction, so 85 rejects the DECLARATION instead (COBOL0902) and
      *> is not claimed here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB664NEGP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P   USAGE POINTER.
       01 TGT PIC X(4).
       01 A66 PIC X(40).
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF TGT
           MOVE SPACES TO A66
           STRING P DELIMITED BY SIZE INTO A66
           DISPLAY "A66=[" A66 "]"
           STOP RUN.
*>--- test
*> id: pb664-string-sender-usage
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
      *> ISO 14.9.43.3 SR1: "All literals shall be described as alphanumeric, boolean, or national literals, and
      *> all identifiers, except identifier-4, shall be described implicitly or explicitly as usage display or
      *> national."  Identifier-4 is the WITH POINTER item, so identifier-1 - the SENDING operand - is covered
      *> by the same sentence that covers identifier-3.  A USAGE BINARY item is neither display nor national.
      *> This screen existed only at identifier-3, so the sending position reached OperandText's
      *> sending-image renderer and rendered whatever the carrier's .ToString() gave (kb/Work PB664).
      *> The rule is COBOL-85 and unchanged since, so every edition rejects.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB664NEGU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CMP PIC 9(4) COMP VALUE 1234.
       01 A66 PIC X(40).
       PROCEDURE DIVISION.
           MOVE SPACES TO A66
           STRING CMP DELIMITED BY SIZE INTO A66
           DISPLAY "A66=[" A66 "]"
           STOP RUN.
*>--- test
*> id: pb4089_string_into_numeric_display
*> rules: [SR-14.9.43.3-1, GR-14.9.43.4-3, GR-14.9.43.4-6, GR-14.9.43.4-7]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> PB4089 - a numeric item of usage display as the STRING statement's
      *>   identifier-3 holds CHARACTERS, and only the positions written change.
      *> cite.py --check 14.9.43.3 "all identifiers, except identifier-4, shall
      *>   be described implicitly or explicitly as usage display or national"
      *>   -> OK  14.9.43.3 1)  (a numeric item of usage display is legal; SR5
      *>   forbids only an edited item and the JUSTIFIED clause)
      *> cite.py --check 14.9.43.4 "in accordance with the MOVE statement rules
      *>   for alphanumeric-to-alphanumeric moves" -> OK  14.9.43.4 3) a)
      *> cite.py --check 14.9.43.4 "the moves behave as though the characters
      *>   were moved one at a time" -> OK  14.9.43.4 6)
      *> cite.py --check 14.9.43.4 "only the portion of the data item referenced
      *>   by identifier-3 that was referenced during the execution of the STRING
      *>   statement is changed" -> OK  14.9.43.4 7)
      *> Derivation (each receiver is shown through a reference modification,
      *>   which is an alphanumeric item over the receiver's character positions,
      *>   so no numeric reading intervenes):
      *>   A N PIC 9(6) holds 123456. "AB" moves one character at a time into
      *>     positions 1 and 2 (pointer 1, GR5); positions 3-6 keep "3456" (GR7):
      *>     "AB3456". It is not re-read as a number: 3456 would give 003456.
      *>   B the same N holds 123456 again and the pointer is 3: "CD" fills
      *>     positions 3 and 4, the pointer becomes 5 (GR6): "12CD56".
      *>   C SS PIC S9(6) SIGN TRAILING SEPARATE holds 123456 and so the seven
      *>     characters "123456+" (the sign has its own character position).
      *>     "AB" fills 1-2 and the sign position is untouched: "AB3456+".
      *>   D pointer 7 is the sign position, which receives "-": "123456-".
      *>   E the characters written may be digits: N holds 123456, pointer 5,
      *>     "99" fills 5-6: "123499" is a valid number and ADD 1 gives 123500.
      *>   F the receiver is one occurrence of a table: TE(2) holds 1234, "ZZ"
      *>     fills 1-2 -> "ZZ34"; the other occurrences keep 1234.
      *>   G the receiver shares its storage with a REDEFINES item: the same
      *>     characters AB34 are seen through the redefining item.
      *>   H the RECEIVER is the redefining item: G4 redefines G3, which holds
      *>     1234; "XY" fills positions 1-2 of the one storage area, so G3
      *>     reads "XY34" (GR6, GR7). A redefining item owns no storage of its
      *>     own, so the characters reach the item it redefines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4089A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(6) VALUE 123456.
       01 SS PIC S9(6) SIGN TRAILING SEPARATE VALUE 123456.
       01 PT PIC 9 VALUE 1.
       01 TB.
          05 TE PIC 9(4) OCCURS 3 VALUE 1234.
       01 IX PIC 9 VALUE 2.
       01 G1 PIC 9(4) VALUE 1234.
       01 G2 REDEFINES G1 PIC 9(4).
       01 G3 PIC 9(4) VALUE 1234.
       01 G4 REDEFINES G3 PIC 9(4).
       PROCEDURE DIVISION.
           STRING "AB" DELIMITED BY SIZE INTO N
           DISPLAY "A[" N(1:6) "]"
           MOVE 123456 TO N
           MOVE 3 TO PT
           STRING "CD" DELIMITED BY SIZE INTO N WITH POINTER PT
           DISPLAY "B[" N(1:6) "] " PT
           STRING "AB" DELIMITED BY SIZE INTO SS
           DISPLAY "C[" SS(1:7) "]"
           MOVE 123456 TO SS
           MOVE 7 TO PT
           STRING "-" DELIMITED BY SIZE INTO SS WITH POINTER PT
           DISPLAY "D[" SS(1:7) "]"
           MOVE 123456 TO N
           MOVE 5 TO PT
           STRING "99" DELIMITED BY SIZE INTO N WITH POINTER PT
           ADD 1 TO N
           DISPLAY "E[" N "]"
           STRING "ZZ" DELIMITED BY SIZE INTO TE(IX)
           DISPLAY "F[" TE(1) "/" TE(2)(1:4) "/" TE(3) "]"
           STRING "AB" DELIMITED BY SIZE INTO G1
           DISPLAY "G[" G2(1:4) "]"
           STRING "XY" DELIMITED BY SIZE INTO G4
           DISPLAY "H[" G3(1:4) "/" G4(1:4) "]"
           GOBACK.
END PROGRAM PB4089A.
*>--- test
*> id: pb88-string-into-variable-length-group
*> rules: [SR-14.9.43.3-11, SR-14.9.48.3-10]
*> portable: unverified
*>---
      *> ISO 14.9.43.3 SR11: identifier-1, -2 or -3 "shall not specify a variable-length group" - a group with a
      *> DYNAMIC LENGTH elementary item subordinate to it (8.5.1.12). kb/Work PB88: unchecked before; COBOL1651.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NSTRVLG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VG.
          05 VA PIC X(2).
          05 VD PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           STRING "AB" DELIMITED SIZE INTO VG.
           STOP RUN.
*>--- test
*> id: pb88-string-into-strong-group
*> rules: [SR-14.9.43.3-6]
*> portable: unverified
*>---
      *> ISO 14.9.43.3 SR6: "Identifier-3 shall not reference a strongly-typed group item." kb/Work PB88: this rule
      *> was not checked at all; COBOL1651 at bind now (the same Reject site as SR4/SR5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NSTRSTG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST-T TYPEDEF STRONG.
          05 SA PIC X(4).
          05 SB PIC X(4).
       01 ST TYPE ST-T.
       PROCEDURE DIVISION.
           STRING "AB" DELIMITED SIZE INTO ST.
           STOP RUN.
*>--- test
*> id: pb1182-string-non-integer-sender
*> rules: [SR-14.9.43.3-8]
*> portable: unverified
*>---
      *> ISO 14.9.43.3 SR8 (kb/Work PB1182): "Where identifier-1 or identifier-2 is an elementary numeric data item, it
      *> shall be described as an integer without the symbol 'P' in its picture character-string." N1 is PIC 9V9. The
      *> program compiled and sent "12"; it is refused at bind (COBOL1651). The other forms (99P, PP99, the
      *> DELIMITED BY identifier, the UNSTRING 99P / bit-group / strongly-typed-group receivers and a constant-name
      *> sender) are rows of StringUnstringOperandScreenTests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1182NSR8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9V9 VALUE 1.2.
       01 OUT1 PIC X(10) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN.
           STRING N1 DELIMITED BY SIZE INTO OUT1
           STOP RUN.
