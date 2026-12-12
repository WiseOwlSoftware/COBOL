*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1508-options-clause-out-of-order
*> rules: [FMT-11.9.2]
*> portable: unverified
*>---
      *> ISO 11.9.2 prints ARITHMETIC before DEFAULT ROUNDED, and 5.2.1 binds that sequence ("shall be
      *> written ... in the sequence given in the general format, unless otherwise specified by the rules
      *> of that format" - 11.9.3 specifies nothing of the kind). kb/Work PB1508: this compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1508NA.
       OPTIONS.
           DEFAULT ROUNDED MODE IS TRUNCATION
           ARITHMETIC IS NATIVE.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb1508-options-clause-repeated
*> rules: [FMT-11.9.2]
*> portable: unverified
*>---
      *> ISO 11.9.2 encloses the arithmetic-clause in its own bracket with no ellipsis, so it is written at
      *> most once (5.2.6.2, 5.2.7). kb/Work PB1508: the repeat compiled clean and the LAST clause won.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1508NB.
       OPTIONS.
           ARITHMETIC IS NATIVE
           ARITHMETIC IS NATIVE.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb1508_options_printed_sequence
*> rules: [FMT-11.9.2, FMT-11.9.10.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 11.9.2 (kb/Work PB1508): all seven OPTIONS clauses, written in the sequence the general
      *> format prints them (5.2.1 - no 11.9.3 rule frees the order), compile and take effect.
      *> INITIALIZE writes its storage-section alternatives WORKING-STORAGE then LOCAL-STORAGE: they sit in
      *> CHOICE INDICATORS (11.9.10.2), so 5.2.6.4 admits them "in any order", each once.
      *> Expected values from the spec:
      *>   - DEFAULT ROUNDED MODE IS TRUNCATION (11.9.6): COMPUTE B ROUNDED = 1.5 into PIC 9 gives 1.
      *>   - INITIALIZE ... TO X"5A" (11.9.10.4): W, with no VALUE clause, starts as "ZZZZ".
      *> FLOAT-DECIMAL is the declined A.3 item 13 clause (COBOL2424, a warning) and is accepted inert.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1508S.
       OPTIONS.
           ARITHMETIC IS NATIVE
           DEFAULT ROUNDED MODE IS TRUNCATION
           ENTRY-CONVENTION IS COBOL
           FLOAT-BINARY IS HIGH-ORDER-LEFT
           FLOAT-DECIMAL IS HIGH-ORDER-RIGHT DECIMAL-ENCODING
           INITIALIZE WORKING-STORAGE LOCAL-STORAGE TO X"5A"
           INTERMEDIATE ROUNDING IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9V9 VALUE 1.5.
       01 B PIC 9.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE B ROUNDED = A.
           DISPLAY "B=" B " W=[" W "]".
           GOBACK.
END PROGRAM PB1508S.
*>--- test
*> id: pb2296_method_options_arithmetic_reaches_body
*> rules: [GR-11.9.4-1, GR-11.9.5.2-3, RV-15.84.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB2296 - a METHOD's own OPTIONS paragraph governs the arithmetic of its whole body, not only its
      *> LOCAL-STORAGE initial state (ISO 11.9.4 GR1: the clauses of an OPTIONS paragraph "apply to the source element in
      *> which they are specified"; a method definition is a source element of its own, 3.164). The method M1 alone writes
      *> ARITHMETIC IS STANDARD-DECIMAL, and the class and the program do not. Under it ISO 15.84.4 2) fixes
      *> FUNCTION SQRT(2) exactly: "the exact square root of argument-1 rounded to 34 digits according to the rules for
      *> standard-decimal arithmetic" = 1.414213562373095048801688724209698; the store into the scale-30 receiver
      *> truncates (no ROUNDED is written) -> 1.414213562373095048801688724209. The method's emitted arithmetic used the
      *> unit's mode (the binary64 root, 1.414213562373095145474621858738), because the emitter's scoped OPTIONS override
      *> covered the LOCAL-STORAGE initializers only.
       IDENTIFICATION DIVISION.
       CLASS-ID. CPB2296 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS CPB2296.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R PIC 9V9(30).
       PROCEDURE DIVISION.
       P.
           COMPUTE R = FUNCTION SQRT(2)
           IF R = 1.414213562373095048801688724209
               DISPLAY "M1 SQRT2 OK"
           ELSE
               DISPLAY "M1 SQRT2 BAD " R
           END-IF
           GOBACK.
       END METHOD M1.
       END OBJECT.
       END CLASS CPB2296.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2296M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CPB2296.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O OBJECT REFERENCE CPB2296.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CPB2296 "NEW" RETURNING O
           INVOKE O "M1"
           GOBACK.
       END PROGRAM PB2296M.
*>--- test
*> id: pb60_nested_configuration_inheritance
*> rules: [GR-11.9.4-1, GR-12.3.4-1, GR-12.3.6.4-1, GR-12.3.6.4-11, AR-15.67.3-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB60 (AR-15.67.3-5) - a container's CONFIGURATION SECTION and OPTIONS apply to its contained
      *> programs. 12.3.4 GR1: "The entries explicitly or implicitly specified in the configuration section
      *> of a source unit that contains other source units apply to each directly or indirectly contained
      *> source unit"; 12.3.3 SR1 forbids the containee a configuration section of its own, so it CANNOT
      *> restate them. 11.9.4 GR1: OPTIONS clauses "apply to the source element in which they are specified
      *> and to all source elements contained in that source element unless overridden by a clause in an
      *> OPTIONS paragraph in a contained source element". Before this landing only the REPOSITORY sets were
      *> inherited: inside a contained program of a DECIMAL-POINT IS COMMA unit NUMVAL("123,45") valued 0
      *> and NUMVAL("123.45") valued 123.45 - the exact inversion of 15.67.3 r5, undiagnosed.
      *> INNER (no OPTIONS, no configuration section):
      *>   NV:  15.67.3 r5 - under the inherited DECIMAL-POINT IS COMMA the comma is NUMVAL's decimal
      *>        separator: NUMVAL("123,45") = 123.45, edited through a comma-decimal PICTURE (GR14b).
      *>   NVP: "123.45" does not conform in comma mode (the period is not a NUMVAL character) - EC default 0.
      *>   ED:  the numeric literal 1234,5 (GR14a) edited by PIC ##.##9,99 with the inherited CURRENCY
      *>        SIGN "#": #1.234,50 (grouping '.', decimal ',').
      *>   CLASS: the inherited CLASS HEXDIG (8.8.4.1.4) - "1A9F" is all hex digits.
      *>   PCS: the inherited PROGRAM COLLATING SEQUENCE REV ("B" before "A", 12.3.6 GR11) makes "A" > "B".
      *>   SW:  the inherited switch mnemonic/condition (12.3.7 GR2/GR3) - SET SW1 TO ON, then SW1-ON.
      *>   ARITH: the inherited OPTIONS ARITHMETIC IS STANDARD-DECIMAL - 2 / 7 * 7 is exact 2,000000 in
      *>        SDIDI arithmetic (8.8.1.5) where native clips 2/7 to the working scale first (1,999999).
      *> INNER2 (its own OPTIONS. ARITHMETIC IS NATIVE.) - 11.9.4 GR1's override: 1,999999; the SPECIAL-NAMES
      *>   still inherit (comma decimal in the edited image).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB60CFGOUTER.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XX
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON OFF STATUS IS SW1-OFF
           ALPHABET REV IS "B" "A"
           CLASS HEXDIG IS "0" THRU "9" "A" THRU "F"
           CURRENCY SIGN IS "#"
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DUMMY PIC X.
       PROCEDURE DIVISION.
           CALL "PB60CFGINNER".
           CALL "PB60CFGINNER2".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB60CFGINNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R    PIC S9(9)V9(6).
       01 E    PIC -(9)9,9(6).
       01 ED   PIC ##.##9,99.
       01 X    PIC X(4) VALUE "1A9F".
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION NUMVAL("123,45").
           MOVE R TO E.
           DISPLAY "NV=" E.
           COMPUTE R = FUNCTION NUMVAL("123.45").
           MOVE R TO E.
           DISPLAY "NVP=" E.
           MOVE 1234,5 TO ED.
           DISPLAY "ED=" ED.
           IF X IS HEXDIG
               DISPLAY "CLASS=YES"
           ELSE
               DISPLAY "CLASS=NO"
           END-IF.
           IF "A" > "B"
               DISPLAY "PCS=REV"
           ELSE
               DISPLAY "PCS=NATIVE"
           END-IF.
           SET SW1 TO ON.
           IF SW1-ON
               DISPLAY "SW=ON"
           ELSE
               DISPLAY "SW=OFF"
           END-IF.
           COMPUTE R = 2 / 7 * 7.
           MOVE R TO E.
           DISPLAY "ARITH=" E.
           GOBACK.
       END PROGRAM PB60CFGINNER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB60CFGINNER2.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R    PIC S9(9)V9(6).
       01 E    PIC -(9)9,9(6).
       PROCEDURE DIVISION.
           COMPUTE R = 2 / 7 * 7.
           MOVE R TO E.
           DISPLAY "ARITH2=" E.
           GOBACK.
       END PROGRAM PB60CFGINNER2.
       END PROGRAM PB60CFGOUTER.
*>--- test
*> id: pb1508_options_period_bracket
*> rules: [SR-11.9.3-1, FMT-11.9.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 11.9.2 (kb/Work PB1508): the OPTIONS paragraph's general format prints `OPTIONS.`, seven
      *> separate clause brackets and then an INDEPENDENT `[.]` bracket. 5.2.6.2 lets a bracketed portion
      *> be written or omitted, and 11.9.3 SR1 ("If any of the clauses are specified, then there shall be a
      *> terminating separator period") requires the period only when a clause is written - so with no
      *> clause the period may still be written: `OPTIONS. .` (both on one line, PB1508P) and `OPTIONS.`
      *> with the period on a line of its own (PB1508Q) mean what `OPTIONS.` means. They used to be
      *> COBOL0001 "unexpected '.'". PB1508R writes a clause and its required terminating period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1508P.
       OPTIONS. .
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "P: EMPTY OPTIONS WITH ITS PERIOD".
           CALL "PB1508Q".
           CALL "PB1508R".
           GOBACK.
       END PROGRAM PB1508P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1508Q.
       OPTIONS.
           .
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "Q: THE PERIOD ON ITS OWN LINE".
           GOBACK.
       END PROGRAM PB1508Q.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1508R.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE W = 1 / 4.
           DISPLAY "R: W=" W.
           GOBACK.
       END PROGRAM PB1508R.
