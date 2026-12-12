      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4284-reserved-header-after-the-last-sentence
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4284 - "ZERO." written as a paragraph header after the
      *>   last sentence of P0. ZERO is reserved at every edition and begins
      *>   no statement, so the text is a paragraph-name that is a reserved
      *>   word, which ISO 8.3.2.1 1) refuses ("Reserved words shall not be
      *>   used as user-defined words or system-names"): COBOL0901 naming
      *>   ZERO, as every other reserved paragraph-name draws. It fails if
      *>   the report is the bare COBOL0001 or COBOL5506 at ZERO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4284N.
       PROCEDURE DIVISION.
       P0.
           STOP RUN.
       ZERO.
       P1.
           EXIT.
      *>--- test
      *> id: pb4297-communication-reserved-85-2002
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4297 - the edition half of
      *>   pb4297_communication_user_defined_from_2014. COMMUNICATION is
      *>   reserved at COBOL-85 and on the 2002 8.9 list, so 8.3.2.1 1)
      *>   ("Reserved words shall not be used as user-defined words or
      *>   system-names") refuses it as a data-name at 85 and 2002.
      *>   Expected: COBOL0901 naming COMMUNICATION. It fails if the
      *>   gate admits a word the edition reserves.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4297C02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 COMMUNICATION PIC X(4) VALUE "COMM".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY COMMUNICATION
           STOP RUN.
      *>--- test
      *> id: pb4297-position-reserved-at-85
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4297 - the edition half of
      *>   pb4297_1985_words_user_defined_from_2002. POSITION is a
      *>   COBOL-85 reserved word (the MULTIPLE FILE TAPE clause's
      *>   POSITION phrase; reserved-words.json r85 true), so 8.3.2.1 1)
      *>   ("Reserved words shall not be used as user-defined words or
      *>   system-names") refuses it as a data-name at 85, and only
      *>   there. Expected: COBOL0901 naming POSITION. It fails if the
      *>   gate admits a word the edition reserves.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4297P85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 POSITION PIC X VALUE "L".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY POSITION
           STOP RUN.
      *>--- test
      *> id: pb4297_1985_words_user_defined_from_2002
      *> rules: [SR-8.3.2.1-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4297 - 8.3.2.1 1): "Reserved words shall not be
      *>   used as user-defined words or system-names." The words below
      *>   are COBOL-85 reserved words (the Debug and Segmentation
      *>   modules, MEMORY SIZE, RERUN, MULTIPLE FILE TAPE, ALTER ...
      *>   PROCEED, the COBOL of ENTER) that the 2002 standard's own
      *>   8.9 list does not hold (tests/version-matrix/reserved-words-
      *>   2002.json), that the 2009 draft's 8.9 does not hold, and that
      *>   the 2023 8.9 does not hold (cite.py --check 8.9 "The
      *>   following is the list of reserved words"). So from 2002 on
      *>   each is a user-defined word and this program declares and
      *>   displays a data item of each name. Expected output, from the
      *>   VALUE clauses in declaration order: "ABCDEFGHIJKLMNOPQ".
      *>   It fails if any word is still refused as reserved at 2002 or
      *>   2014 (COBOL0901), as GnuCOBOL's per-standard lists, which add
      *>   implementor words, made it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4297W85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CLOCK-UNITS    PIC X VALUE "A".
       01 COBOL          PIC X VALUE "B".
       01 DEBUG-CONTENTS PIC X VALUE "C".
       01 DEBUG-ITEM     PIC X VALUE "D".
       01 DEBUG-LINE     PIC X VALUE "E".
       01 DEBUG-NAME     PIC X VALUE "F".
       01 DEBUG-SUB-1    PIC X VALUE "G".
       01 DEBUG-SUB-2    PIC X VALUE "H".
       01 DEBUG-SUB-3    PIC X VALUE "I".
       01 EVERY          PIC X VALUE "J".
       01 MODULES        PIC X VALUE "K".
       01 POSITION       PIC X VALUE "L".
       01 PROCEDURES     PIC X VALUE "M".
       01 PROCEED        PIC X VALUE "N".
       01 REFERENCES     PIC X VALUE "O".
       01 SEGMENT-LIMIT  PIC X VALUE "P".
       01 WORDS          PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY CLOCK-UNITS COBOL DEBUG-CONTENTS DEBUG-ITEM
                   DEBUG-LINE DEBUG-NAME DEBUG-SUB-1 DEBUG-SUB-2
                   DEBUG-SUB-3 EVERY MODULES POSITION PROCEDURES
                   PROCEED REFERENCES SEGMENT-LIMIT WORDS
           GOBACK.
       END PROGRAM PB4297W85.
      *>--- test
      *> id: pb4297_communication_user_defined_from_2014
      *> rules: [SR-8.3.2.1-1]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4297 - 8.3.2.1 1): "Reserved words shall not be
      *>   used as user-defined words or system-names." COMMUNICATION is
      *>   on the 2002 8.9 list (the communication facility is obsolete
      *>   there) and on neither the 2009 draft's 8.9 nor the 2023 8.9:
      *>   the facility is removed from the 2014 standard, and its other
      *>   words (CD, DISABLE, ENABLE, ...) already leave the list at
      *>   2014. So from 2014 on it is a user-defined word. Expected
      *>   output: "COMM". It fails if the word is still refused at 2014
      *>   (COBOL0901), as GnuCOBOL's 2014 list made it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4297C14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 COMMUNICATION PIC X(4) VALUE "COMM".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY COMMUNICATION
           GOBACK.
       END PROGRAM PB4297C14.
      *>--- test
      *> id: pb4297_infinity_words_user_defined
      *> rules: [SR-8.3.2.1-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB4297 - 8.3.2.1 1): "Reserved words shall not be
      *>   used as user-defined words or system-names." NEGATIVE-INFINITY
      *>   and POSITIVE-INFINITY are on no edition's 8.9 list: the 1985
      *>   and 2002 standards do not have them, the 2009 draft lists them
      *>   in 8.10 as context-sensitive words of its ROUNDED phrase (a
      *>   context-sensitive word is a user-defined word outside its
      *>   context), and the 2023 standard has neither. So at every
      *>   edition each is a user-defined word. Expected output: "NP".
      *>   It fails if either is refused as reserved (COBOL0901), as
      *>   GnuCOBOL's 2002 and 2014 lists made them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4297INF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NEGATIVE-INFINITY PIC X VALUE "N".
       01 POSITIVE-INFINITY PIC X VALUE "P".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY NEGATIVE-INFINITY POSITIVE-INFINITY
           EXIT PROGRAM.
       END PROGRAM PB4297INF.
      *>--- test
      *> id: pb655_post85_words_user_words
      *> rules: [SR-8.3.2.1-1]
      *> accept: [85]
      *>---
      *> kb/Work PB6904 (review R1-4): the native character set is
      *> "The implementor-defined character set" (§1985:III.2 p179),
      *> and a CLASS THRU phrase names "the contiguous characters in
      *> the native character set" between its two literals
      *> (§1985:VI.4.5.4 GR10), so only those two end characters are
      *> in the class for certain and no character is outside it for
      *> certain. The class tests here read only end characters.
      *> ISO 8.9 + 8.3.2.1 1) - words the 2002 reserved-word list ADDED are ordinary
      *> user-defined words in COBOL-85 (kb/Work PB655). GOBACK, NULL, TYPEDEF, SELF,
      *> OBJECT and RETURNING are r85 false in reserved-words.json, yet each is a lexer
      *> token because the 2002 formats spell it; every use below is legal COBOL-85.
      *> Legs, one per way a name can reach the parser:
      *>  - data-names declared at level 01 (the reservedGatedWord definition slot);
      *>  - an INDEX-NAME (INDEXED BY OBJECT) and a SPECIAL-NAMES CLASS-NAME
      *>    (CLASS RETURNING) - slots that do not offer reservedGatedWord, freed by the
      *>    syntax-error witness of the token-level gate;
      *>  - NULL and GOBACK as NON-FIRST DISPLAY operands, where each is also the
      *>    leading keyword of a 2002 construct;
      *>  - GOBACK inside an arithmetic SUBSCRIPT (SELF (GOBACK + 1)), which the binder
      *>    re-parses as a fragment - the fragment must read the word as the tree does.
      *> Expected output read off the VALUE clauses, the MOVEs and the CLASS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB655-POST85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS RETURNING IS "A" THRU "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GOBACK            PIC 9 VALUE 1.
       01  NULL              PIC X(2) VALUE "NU".
       01  TYPEDEF           PIC X(2) VALUE "TD".
       01  WS-T.
           05  SELF          PIC X OCCURS 3 INDEXED BY OBJECT.
       01  X                 PIC X(3) VALUE "ACA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "P" TO SELF (1)
           MOVE "Q" TO SELF (GOBACK + 1)
           SET OBJECT TO 3
           MOVE "R" TO SELF (OBJECT)
           DISPLAY "G=" GOBACK " " NULL " " TYPEDEF
           DISPLAY "S=" SELF (1) SELF (2) SELF (3)
           IF X IS RETURNING DISPLAY "C=Y" ELSE DISPLAY "C=N" END-IF
           EXIT PROGRAM.
       END PROGRAM PB655-POST85.
      *>--- test
      *> id: pb656_directive_words_as_user_words
      *> rules: [SR-8.3.2.1-2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB656 - ISO 8.3.2.1 2): "Compiler-directive words,
      *>   except those that are also reserved words, may be used as
      *>   user-defined words and system-names." (cite.py --check
      *>   8.3.2.1 -> OK  8.3.2.1 2)). Each word below is in the 8.12
      *>   list and NOT in the 2023 8.9 list, so at 2023 it is a
      *>   computer-name (a system-name, 8.3.2.3), a data-name, a
      *>   condition-name, a section-name and a paragraph-name - in the
      *>   same compilation as the directives that spell them. COBOL is
      *>   a reserved word at 85 only: neither the 2002 8.9 list nor the
      *>   2009 draft's holds it (kb/Work PB4297; conformance:pb4297_
      *>   1985_words_user_defined_from_2002; docs/CONFORMANCE D-RW3).
       >>DEFINE PB656V AS 5
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB656DW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. DEFINE.
       OBJECT-COMPUTER. PROPAGATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 COBOL      PIC X(3) VALUE "CBL".
       01 TURN       PIC 9    VALUE 3.
       01 PUSH       PIC X    VALUE "P".
       01 LISTING    PIC X(2) VALUE "LS".
       01 PARAMETER  PIC 99   VALUE 42.
       01 LEAP-SECOND PIC 9   VALUE 1.
       01 FIXED      PIC X    VALUE "F".
       01 EQUATE     PIC 9    VALUE 0.
           88 CHECKING        VALUE 7.
       PROCEDURE DIVISION.
       UNDEFINE SECTION.
       POP.
           DISPLAY COBOL " " TURN " " PUSH " " LISTING
           DISPLAY PARAMETER " " LEAP-SECOND " " FIXED
           SET CHECKING TO TRUE
           IF CHECKING
               DISPLAY "CK=" EQUATE
           END-IF
       >>IF PB656V = 5
           DISPLAY "DEFINED"
       >>END-IF
           GOBACK.
       END PROGRAM PB656DW.
      *>--- test
      *> id: pb2721_context_word_user_word_slots
      *> rules: [SR-8.3.2.1-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB2721 + PB2732 - a user-defined word that is a
      *> context-sensitive word with a lexer token is the same word
      *> in its REFERENCE slot as in its DECLARING slot, and an
      *> index-name is a DEFINING word.
      *>  §2023:8.3.2.1 SR3: "Context-sensitive words may be used as
      *>    user-defined words and system-names in contexts other
      *>    than the language construct in which they are defined"
      *>    (§2023:8.10: CAPACITY OCCURS clause, CYCLE EXIT statement,
      *>    BYTES RECORD clause, FOREVER RETRY phrase).
      *>  §2023:13.18.57.2 Format 1: TYPE TO type-name-1.
      *>  §2023:8.4.3.2.2: [ FUNCTION ] function-prototype-name-1 ...
      *>  §2023:13.18.38.2: [ INDEXED BY { index-name-1 } ... ]
      *> cite.py --check:
      *>  OK  §2023:8.3.2.1 SR3  (General)
      *>  OK  §2023:8.10   (Context-sensitive words) | CAPACITY | CYCLE |
      *>      | BYTES | FOREVER |
      *>  OK  §2023:13.18.57.2   (General formats)  TO type-name-1
      *>  OK  §2023:8.4.3.2.2   (General format)  function-prototype-name-1
      *>  OK  §2023:13.18.38.2   (General formats)  BY { index-name-1 }
      *> Derivation: TYPE CYCLE makes T7 a PIC 9(3) item, so MOVE 7
      *>  gives 007; TYPE TO BYTES makes T4 a PIC X(4) item.
      *>  FUNCTION CAPACITY(3) returns 3 * 2 = 6 into a PIC 9 item.
      *>  INDEXED BY FOREVER, I2 declares two indexes (the comma is
      *>  a separator, §2023:8.3.5): SET FOREVER TO 2, SET I2 TO FOREVER,
      *>  MOVE "Q" TO TB (I2) changes the 2nd of "ZZZ" -> ZQZ.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. CAPACITY.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING A RETURNING R.
           COMPUTE R = A * 2
           GOBACK.
       END FUNCTION CAPACITY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2721US.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION CAPACITY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CYCLE TYPEDEF PIC 9(3).
       01 BYTES TYPEDEF PIC X(4).
       01 T7 TYPE CYCLE.
       01 T4 TYPE TO BYTES.
       01 V PIC 9 VALUE 3.
       01 G.
          05 TB PIC X OCCURS 3 INDEXED BY FOREVER, I2 VALUE "Z".
       PROCEDURE DIVISION.
           MOVE 7 TO T7
           MOVE "WXYZ" TO T4
           DISPLAY "TYPE=" T7 " " T4
           DISPLAY "FN=" FUNCTION CAPACITY(V)
           SET FOREVER TO 2
           SET I2 TO FOREVER
           MOVE "Q" TO TB (I2)
           DISPLAY "IX=" TB (1) TB (2) TB (3)
           GOBACK.
       END PROGRAM PB2721US.
      *>--- test
      *> id: pb655_context_sensitive_user_words
      *> rules: [SR-8.3.2.1-3]
      *> accept: [85]
      *>---
      *> ISO 8.3.2.1 3) - "Context-sensitive words may be used as user-defined words
      *> and system-names in contexts other than the language construct in which they
      *> are defined" (kb/Work PB655). SIGNED, RECURSIVE, CYCLE, PREVIOUS and YYYYMMDD
      *> are 8.10 context-sensitive words with no 8.9 row at any edition, so every use
      *> below is legal at 85, 2002, 2014 and 2023 - and each was a raw COBOL0001 parse
      *> error because the lexer tokenizes the word and no cobolWord row admitted it.
      *> Legs: plain names, a subscripted table, qualification, non-first DISPLAY
      *> operands. Expected output read off the VALUE clauses and the MOVEs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB655-CS-WORDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-G.
           05  SIGNED        PIC X(2) VALUE "SG".
           05  RECURSIVE     PIC X(2) VALUE "RC".
           05  CYCLE         PIC X(2) VALUE "CY".
       01  WS-T.
           05  PREVIOUS      PIC X(2) OCCURS 2.
       01  YYYYMMDD          PIC 9 VALUE 2.
       01  YYYYMMDD-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "P1" TO PREVIOUS (1)
           MOVE "P2" TO PREVIOUS (YYYYMMDD)
           DISPLAY "S=" SIGNED " " RECURSIVE " " CYCLE
           DISPLAY "Q=" CYCLE OF WS-G
           MOVE YYYYMMDD TO YYYYMMDD-E
           DISPLAY "P=" PREVIOUS (1) PREVIOUS (2) " Y=" YYYYMMDD-E
           EXIT PROGRAM.
       END PROGRAM PB655-CS-WORDS.
      *>--- test
      *> id: l1c03_system_name_as_user_word
      *> rules: [SR-8.3.2.1-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.2.1 SR4 — one word used both as a system-name and as a
      *> user-defined word
      *>
      *> "4) A given word may be used as a system-name and as a
      *> user-defined word, subject to the rules
      *> specified in 8.3.2.2, User-defined words, and 8.3.2.3,
      *> System-names."
      *>   cite.py: OK  §2023:8.3.2.1 SR4  (General)
      *> The 8.3.2.3 half: "Within an implementation, a given
      *> system-name shall not belong to more than one
      *> of the following types of system-names: device-name,
      *> feature-name, and switch-name."
      *>   cite.py: OK  §2023:8.3.2.3.1   (General)
      *> DISPLAY UPON: "Mnemonic-name-1 shall be specified in the
      *> SPECIAL-NAMES paragraph of the environment
      *> division and shall be associated with an implementor-defined
      *> device-name"
      *>   cite.py: OK  §2023:14.9.11.3 SR2  (Syntax rules)
      *>
      *> Every system-name below is ALSO declared as a user-defined word
      *> of another type. Rule 4 makes
      *> each pairing legal, so the program compiles, and each word
      *> keeps both meanings:
      *>   MYBOX    computer-name (SOURCE-/OBJECT-COMPUTER) and a
      *>   data-name.
      *>   SYSOUT   device-name (SPECIAL-NAMES) and a data-name.
      *>   CONSOLE  device-name AND the mnemonic-name bound to it
      *>   (CONSOLE IS CONSOLE).
      *>   C01      feature-name (SPECIAL-NAMES, bound to TOP-PAGE) and
      *>   a data-name.
      *>   SWITCH-1 switch-name (SPECIAL-NAMES, bound to SW1) and a
      *>   data-name.
      *>   SYSIN    device-name (not bound here) used as a
      *>   paragraph-name.
      *> Devices CONSOLE and SYSOUT are the standard output
      *> (docs/CONFORMANCE.md rows DOC-A.1-59 and
      *> DOC-A.1-189), so both UPON lines land in stdout.
      *>
      *> DERIVATION of each expected line.
      *>   DISPLAY MYBOX SYSOUT C01 SWITCH-1  -> the four DATA items'
      *>   VALUEs: "MB" "SO" "C1" "S1"
      *>                                         -> "MBSOC1S1". A
      *>                                         binding that resolved
      *>                                         any of these
      *>                                         words as the
      *>                                         system-name would not
      *>                                         print its value.
      *>   DISPLAY ... UPON OUTDEV            -> OUTDEV names device
      *>   SYSOUT: "VIA OUTDEV".
      *>   DISPLAY ... UPON CONSOLE           -> the mnemonic-name
      *>   CONSOLE: "VIA CONSOLE".
      *>   PERFORM SYSIN                      -> the PARAGRAPH SYSIN
      *>   runs: "PARA SYSIN".
      *>   MOVE "XY" TO SYSOUT, DISPLAY       -> the data-name is a
      *>   receiving item: "XY".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C03A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. MYBOX.
       OBJECT-COMPUTER. MYBOX.
       SPECIAL-NAMES.
           SYSOUT IS OUTDEV
           CONSOLE IS CONSOLE
           C01 IS TOP-PAGE
           SWITCH-1 IS SW1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MYBOX     PIC XX VALUE "MB".
       01  SYSOUT    PIC XX VALUE "SO".
       01  C01       PIC XX VALUE "C1".
       01  SWITCH-1  PIC XX VALUE "S1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY MYBOX SYSOUT C01 SWITCH-1.
           DISPLAY "VIA OUTDEV" UPON OUTDEV.
           DISPLAY "VIA CONSOLE" UPON CONSOLE.
           PERFORM SYSIN.
           MOVE "XY" TO SYSOUT.
           DISPLAY SYSOUT.
           EXIT PROGRAM.
       SYSIN.
           DISPLAY "PARA SYSIN".
       END PROGRAM L1C03A.
