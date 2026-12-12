      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4283-bare-verb-header-where-the-word-is-not-reserved
      *> rules: [SR-8.3.2.1-1]
      *> accept: [85]
      *>---
      *> kb/Work PB4283.  VALIDATE is a user-defined word in COBOL-85: ISO 8.9 reserves it from COBOL-2002, and 8.3.2.1 1)
      *> ("Reserved words shall not be used as user-defined words or system-names"; cite.py --check 8.3.2.1 -> OK)
      *> forbids only a reserved word.  So the sentence VALIDATE. is a paragraph header here, referenced or not: the bare-verb
      *> decision (header only where the program names the word as a procedure) is asked of a word the edition RESERVES.
      *> Output: A, and the paragraph VALIDATE is never entered.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4283LG.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "A".
           EXIT PROGRAM.
       VALIDATE.
           DISPLAY "NEVER".
       END PROGRAM PB4283LG.
      *>--- test
      *> id: pb4359_numval_c_anycase_free_word_85
      *> rules: [SR-8.3.2.1-1]
      *> accept: [85]
      *>---
      *> ANYCASE AND LOCALE ARE USER-DEFINED WORDS AT COBOL-85 (kb/Work PB4359, review round 1). Both are reserved
      *> words only from 2002 (8.9; reserved-words.json r85 false), and 8.3.2.1 rule 1 forbids a RESERVED word as a
      *> user-defined word - so at COBOL-85 a program may declare data items of those names, and NUMVAL-C's
      *> argument-2 slot (15.68.2) then names them as OPERANDS: the program is conforming and must not be refused
      *> as if it had written the 2002 keywords. 15.68.4 r1, r2: the currency string argument-2 and the grouping
      *> separator are ignored in the value.
      *>   BYANY - NUMVAL-C("USD1,234.56" ANYCASE) with 01 ANYCASE PIC X(3) VALUE "USD": argument-2 is "USD",
      *>           the value 1234.56.
      *>   BYLOC - NUMVAL-C("EUR9.99" LOCALE) with 01 LOCALE PIC X(3) VALUE "EUR": argument-2 is "EUR", 9.99.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4359FRE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ANYCASE PIC X(3) VALUE "USD".
       01 LOCALE PIC X(3) VALUE "EUR".
       01 R PIC S9(7)V99.
       01  R-E PIC +9999999.99.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION NUMVAL-C("USD1,234.56" ANYCASE)
           IF R = 1234.56
              DISPLAY "BYANY OK"
           ELSE
              MOVE R TO R-E
              DISPLAY "BYANY BAD " R-E
           END-IF
           COMPUTE R = FUNCTION NUMVAL-C("EUR9.99" LOCALE)
           IF R = 9.99
              DISPLAY "BYLOC OK"
           ELSE
              MOVE R TO R-E
              DISPLAY "BYLOC BAD " R-E
           END-IF
           EXIT PROGRAM.
       END PROGRAM PB4359FRE.
      *>--- test
      *> id: pb4933_free_header_words_are_user_words_85
      *> rules: [SR-8.3.2.1-1]
      *> accept: [85]
      *>---
      *> SCREEN, LOCAL-STORAGE, REPOSITORY AND OPTIONS ARE USER-DEFINED WORDS AT COBOL-85
      *> (kb/Work PB4933). The COBOL-85 reserved word list has none of them (ISO 8.9 reserves
      *> them from COBOL-2002), and only a reserved word is refused as a user-defined word
      *> (§2023:8.3.2.1 SR1: "Reserved words shall not be used as user-defined words or
      *> system-names"). Each heads a COBOL-2002 header whose keyword the reservation gate gives
      *> back where its user-word reading fails; this program writes no header, so every occurrence
      *> is the data item and is retyped as one. MOVE puts "A" in each one-character item and
      *> DISPLAY shows the four in order: AAAA. Fails if a reference keeps its keyword token
      *> (a syntax error) or a declaration is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4933U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SCREEN PIC X.
       01 LOCAL-STORAGE PIC X.
       01 REPOSITORY PIC X.
       01 OPTIONS PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE "A" TO SCREEN LOCAL-STORAGE REPOSITORY OPTIONS
           DISPLAY SCREEN LOCAL-STORAGE REPOSITORY OPTIONS.
           EXIT PROGRAM.
       END PROGRAM PB4933U.
      *>--- test
      *> id: pb4958_key_named_typedef_is_a_user_word_85
      *> rules: [SR-8.3.2.1-1]
      *> accept: [85]
      *>---
      *> TYPEDEF IS A USER-DEFINED WORD AT COBOL-85 (kb/Work PB4958). ISO 8.9 reserves it
      *> from COBOL-2002 only, and only a reserved word is refused as a user-defined word
      *> (§2023:8.3.2.1 SR1: "Reserved words shall not be used as user-defined words or
      *> system-names"). The table keys on K and on the item TYPEDEF. In ASCENDING KEY IS
      *> K TYPEDEF the reading of TYPEDEF as the COBOL-2002 TYPEDEF clause (§2023:13.18.58)
      *> parses too, and the reservation gate gives a declared free word its keyword back
      *> only where its user-word reading fails, which it does not here. SEARCH ALL finds
      *> the entry whose keys are "B" and "2", the second, and DISPLAY shows its
      *> occurrence number: 2. Fails if TYPEDEF is read as the clause (COBOL0900).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4958K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 3 ASCENDING KEY IS K TYPEDEF INDEXED BY IX.
             10 K PIC X.
             10 TYPEDEF PIC X.
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE "A" TO K (1).
           MOVE "1" TO TYPEDEF (1).
           MOVE "B" TO K (2).
           MOVE "2" TO TYPEDEF (2).
           MOVE "C" TO K (3).
           MOVE "3" TO TYPEDEF (3).
           SEARCH ALL ENT
               AT END
                   DISPLAY "NOT FOUND"
               WHEN K (IX) = "B" AND TYPEDEF (IX) = "2"
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY N-E.
           EXIT PROGRAM.
       END PROGRAM PB4958K.
      *>--- test
      *> id: pb5804-class-id-computer-name-reserved-2002
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5804, the other edition of the rule. §2023:8.3.2.1
      *> SR1: "Reserved words shall not be used as user-defined words or
      *> system-names." A computer-name is a system-name, and
      *> §2023:8.9 reserves CLASS-ID from COBOL-2002, so OBJECT-COMPUTER. CLASS-ID.
      *> is refused there with COBOL0901 at the word, where the same
      *> program is legal COBOL-85
      *> (pb5804_later_reserved_words_as_computer_names_85). The empty
      *> OBJECT-COMPUTER paragraph followed by a class definition is no
      *> reading either: CLASS-ID. needs a class-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5804R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. CLASS-ID.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: pb5848-sr1-copy-text-name-ordinary
      *> rules: [SR-8.3.2.1-1]
      *> accept: [2023]
      *> files: [PB5848TX.cpy]
      *> portable: unverified
      *>---
      *> The control of the refusals of PB5848: PB5848TX is no reserved
      *> word, so COPY PB5848TX is legal and TXT, described by the
      *> copied entry, prints.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5848C2023.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY PB5848TX.
       PROCEDURE DIVISION.
       P0.
           DISPLAY TXT.
           GOBACK.
       END PROGRAM PB5848C2023.
      *>--- test
      *> id: pb4604-entry-name-extension-word
      *> rules: [SR-8.3.2.1-1, SR-13.16.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB4604.  ENTRY is a word this implementation reserves for a nonstandard extension (ISO 4.2.10 3);
      *> docs/CONFORMANCE.md D-RW1), and 8.3.2.1 1) makes a reserved word of it (cite.py --check 8.3.2.1 "Reserved words
      *> shall not be used as user-defined words" -> OK).  Written where 13.16.3 SR4 puts the entry-name it is that
      *> reservation's fault, which the diagnostic names, not "not a clause of the data description entry".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4604C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ENTRY PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb4604-entry-name-reserved-non-verb
      *> rules: [SR-8.3.2.1-1, SR-13.16.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB4604.  The reserved word at the entry-name slot of pb4604-entry-name-reserved-verb is a verb; this
      *> one is the reserved word TO, which no statement begins with and no edition's reservation gate retypes.  The
      *> slot reads the same: 13.16.3 SR4 puts the entry-name directly after the level-number (cite.py --check 13.16.3
      *> "the entry-name clause shall immediately follow the level-number" -> OK), TO is no clause of the 13.16.2
      *> Format 1 general format, and 8.3.2.1 1) forbids a reserved word as a user-defined word (cite.py --check
      *> 8.3.2.1 "Reserved words shall not be used as user-defined words" -> OK).  Level 05 and an elementary item
      *> under a group show the slot is the entry's, not level 01's.  TO is reserved at every edition (8.9).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4604B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-G.
          05 TO PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb4604-entry-name-reserved-verb
      *> rules: [SR-8.3.2.1-1, SR-13.16.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB4604.  `01 MOVE PIC X.` writes the reserved verb MOVE where the entry-name clause stands.
      *> 13.16.3 SR4: "the entry-name clause shall immediately follow the level-number" and, when it is not specified,
      *> the entry is a filler (cite.py --check 13.16.3 "If no entry-name clause is specified" -> OK).  So the first
      *> word after the level-number is read as the entry-name or as the first clause, and MOVE is no clause of the
      *> 13.16.2 Format 1 general format.  The fault is the name: 8.3.2.1 1) "Reserved words shall not be used as
      *> user-defined words or system-names" (cite.py --check 8.3.2.1 -> OK).  The compiler used to answer COBOL1941,
      *> "'MOVE' is not a clause of the data description entry", which sends the reader to the wrong rule.  MOVE is
      *> reserved at every edition (8.9), so every edition refuses it by naming the reserved word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4604A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MOVE PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb5848-sr1-copy-text-name-add
      *> rules: [SR-8.3.2.1-1, SR-8.3.2.1-5]
      *> files: [ADD.cpy]
      *> portable: unverified
      *>---
      *> §2023:8.3.2.4.1 (cite.py --check: OK): "Reserved words shall
      *> not be used as system-names or user-defined words"; a text-
      *> name is a system-name (§2023:8.3.2.3.1), so a text-name
      *> spelled like the reserved word ADD is refused with COBOL0901
      *> (kb/Work PB5848). The control copies a text-name that is no
      *> reserved word and prints TXT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5848A2023.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY ADD.
       PROCEDURE DIVISION.
       P0.
           DISPLAY TXT.
           STOP RUN.
