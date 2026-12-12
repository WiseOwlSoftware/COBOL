      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c34-strong-type-currency-string-differs
      *> rules: [GR-8.5.3.1-1]
      *> portable: unverified
      *>---
      *> ISO §2023:8.5.3.1 exception 1) — same currency SYMBOL, different
      *>   STRINGS:
      *> the currency symbols do not match.
      *> "Currency symbols match if and only if the corresponding
      *>   currency
      *> strings are the same."
      *> cite.py --check 8.5.3.1 "Currency symbols match if and only
      *>   if the
      *>   corresponding currency strings are the same" -> OK §2023:8.5.3.1
      *>     1)
      *> cite.py --check 14.8.2.2 "If either the formal parameter or the
      *>   corresponding argument is a strongly-typed group item, both
      *>     shall be
      *>   of the same type" -> OK §2023:14.8.2.2 SR2 (Group items)
      *> cite.py --check 12.3.8.4 "if the externalized name of the
      *>   program
      *>   prototype is the externalized name of a program prototype
      *>     definition
      *>   specified in the same compilation group, the details are
      *>     taken from
      *>   that program prototype definition" -> OK §2023:12.3.8.4 GR10b
      *> The prototype L1C34IS and its definition write AMT PIC $$9
      *>   under
      *> CURRENCY SIGN "#" WITH PICTURE SYMBOL "$"; the caller writes
      *>   PIC $$9
      *> under the default currency string "$". Same symbol, different
      *> strings: by exception 1) the PICTUREs do NOT match, the two TC
      *> declarations are not equivalent, and the strongly-typed
      *>   argument A is
      *> not of the same type as the formal L -- the CALL violates
      *>   §2023:14.8.2.2
      *> and must be rejected (COBOL1688,
      *>   call-argument-conformance). The
      *> positive twin 2002/l1c34_strong_type_currency_string_match
      *>   differs
      *> ONLY in the currency clause, so exception 1) is the sole
      *>   reason.
      *> An implementation comparing currency SYMBOLS would accept this.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34IS IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "#" WITH PICTURE SYMBOL "$".
       DATA DIVISION.
       LINKAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC $$9.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
       END PROGRAM L1C34IS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM L1C34IS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC $$9.
       01  A TYPE TC.
       PROCEDURE DIVISION.
           CALL L1C34IS USING A.
           DISPLAY "A=[" A "]".
           STOP RUN.
       END PROGRAM L1C34I.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34IS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "#" WITH PICTURE SYMBOL "$".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC $$9.
       LINKAGE SECTION.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
           MOVE 42 TO AMT OF L.
           DISPLAY "L=[" L "]".
           GOBACK.
       END PROGRAM L1C34IS.
      *>--- test
      *> id: l1c34_strong_type_currency_string_match
      *> rules: [GR-8.5.3.1-1]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> ISO §2023:8.5.3.1 exception 1) — currency symbols match by
      *>   currency STRING
      *> "Currency symbols match if and only if the corresponding
      *>   currency
      *> strings are the same."
      *> cite.py --check 8.5.3.1 "Currency symbols match if and only
      *>   if the
      *>   corresponding currency strings are the same" -> OK §2023:8.5.3.1
      *>     1)
      *> cite.py --check 8.5.3.1 "Two type declarations are considered
      *>   equivalent when they have the same type-name" -> OK §2023:8.5.3.1
      *> cite.py --check 14.8.2.2 "If either the formal parameter or the
      *>   corresponding argument is a strongly-typed group item, both
      *>     shall be
      *>   of the same type" -> OK §2023:14.8.2.2 SR2 (Group items)
      *> cite.py --check 12.3.8.4 "if the externalized name of the
      *>   program
      *>   prototype is the externalized name of a program prototype
      *>     definition
      *>   specified in the same compilation group, the details are
      *>     taken from
      *>   that program prototype definition" -> OK §2023:12.3.8.4 GR10b
      *> cite.py --check 10.6.2 "the signatures of these two
      *>   compilation units
      *>   shall be the same" -> OK §2023:10.6.2 SR2
      *> Separate source units each declare STRONG type TC with one
      *>   item AMT.
      *> The prototype L1C34HS (first, §2023:10.6.2 SR1; its details govern
      *>   the
      *> CALL, §2023:12.3.8.4 GR10b and its definition write AMT PIC UU9
      *>   under
      *> CURRENCY SIGN "$" WITH PICTURE SYMBOL "U"; the caller L1C34H
      *>   writes
      *> PIC $$9 under the default currency sign "$". The currency
      *>   SYMBOLS
      *> differ (U vs $) but the currency STRINGS are both "$", so by
      *> exception 1) the PICTUREs match, the declarations are
      *>   equivalent, and
      *> the strongly-typed argument A is of the same type as the
      *>   formal L
      *> (§2023:14.8.2.2): the program is legal. An implementation comparing
      *> currency SYMBOLS would reject it. The negative twin
      *> negative/l1c34-strong-type-currency-string-differs pins the
      *>   other
      *> direction (same symbol, different strings -> no match).
      *> DERIVATION: the callee moves 42 to AMT; floating insertion
      *>   over the 3
      *> positions of UU9 puts the currency string "$" before 42
      *>                                                     -> L=[$42]
      *> A is the same storage (BY REFERENCE)                -> A=[$42]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34HS IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "$" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       LINKAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC UU9.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
       END PROGRAM L1C34HS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM L1C34HS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC $$9.
       01  A TYPE TC.
       PROCEDURE DIVISION.
           CALL L1C34HS USING A.
           DISPLAY "A=[" A "]".
           STOP RUN.
       END PROGRAM L1C34H.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34HS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "$" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC UU9.
       LINKAGE SECTION.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
           MOVE 42 TO AMT OF L.
           DISPLAY "L=[" L "]".
           GOBACK.
       END PROGRAM L1C34HS.
      *>--- test
      *> id: pb6663-strong-type-currency-nonascii-lowercase-differs
      *> rules: [GR-8.5.3.1-1]
      *> accept: []
      *> portable: unverified
      *>---
      *> kb/Work PB6663. §2023:8.5.3.1 exception 1: "Currency symbols
      *> match if and only if the corresponding currency strings are
      *> the same." The symbol is the lowercase letter e-acute, which
      *> COBOL 2002 folds to no other character (kb/Work PB6162), so
      *> the symbol stays as written in the folded character-string.
      *> The prototype's symbol stands for "EUR", the caller's for
      *> "USD": the strings differ, the PICTUREs do not match, the two
      *> TC types are not the same type and the CALL is refused. The
      *> identity once uppercased the character-string but searched
      *> it for the lowercase symbol, lost the currency string and
      *> called the pair equal. Twin: pb6663-strong-type-currency-nonascii-lowercase-match.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6663NS IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "é".
       DATA DIVISION.
       LINKAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC éé9.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
       END PROGRAM PB6663NS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6663N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "é".
       REPOSITORY.
           PROGRAM PB6663NS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC éé9.
       01  A TYPE TC.
       PROCEDURE DIVISION.
           CALL PB6663NS USING A.
           DISPLAY "A=[" A "]".
           STOP RUN.
       END PROGRAM PB6663N.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6663NS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "é".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC éé9.
       LINKAGE SECTION.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
           MOVE 42 TO AMT OF L.
           GOBACK.
       END PROGRAM PB6663NS.
      *>--- test
      *> id: pb6663-strong-type-currency-nonascii-lowercase-match
      *> rules: [GR-8.5.3.1-1]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB6663. §2023:8.5.3.1 exception 1: currency symbols
      *> match iff their currency strings are the same. The prototype
      *> writes PIC éé9 with CURRENCY SIGN "$" WITH PICTURE SYMBOL
      *> "é" (a lowercase letter outside the COBOL repertoire, kept as
      *> written at COBOL 2002, kb/Work PB6162); the caller writes
      *> PIC $$9 under the default "$". Both strings are "$", so the
      *> PICTUREs match and the CALL is legal. Callee moves 42 to AMT:
      *> floating insertion over 3 positions gives A=[$42].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6663MS IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "$" WITH PICTURE SYMBOL "é".
       DATA DIVISION.
       LINKAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC éé9.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
       END PROGRAM PB6663MS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6663M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB6663MS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC $$9.
       01  A TYPE TC.
       PROCEDURE DIVISION.
           CALL PB6663MS USING A.
           DISPLAY "A=[" A "]".
           STOP RUN.
       END PROGRAM PB6663M.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6663MS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "$" WITH PICTURE SYMBOL "é".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC éé9.
       LINKAGE SECTION.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
           MOVE 42 TO AMT OF L.
           DISPLAY "L=[" L "]".
           GOBACK.
       END PROGRAM PB6663MS.
