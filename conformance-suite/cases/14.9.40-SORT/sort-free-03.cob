*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1c29-sort-collating-slot1-national
*> rules: [SR-14.9.40.3-1]
*> portable: unverified
*>---
      *> ISO §2023:14.9.40.3 SR1 — alphabet-name-1 names a FOR NATIONAL alphabet (IS form)
      *> Rule: "Alphabet-name-1 shall reference an alphabet that defines an
      *> alphanumeric collating sequence."
      *> cite.py --check 14.9.40.3 "Alphabet-name-1 shall reference an
      *>   alphabet that defines an alphanumeric collating sequence"
      *>   -> OK  §2023:14.9.40.3 SR1  (Syntax rules)
      *> §2023:12.3.7.4 GR7b: "When the NATIONAL phrase is specified, ... a
      *> collating sequence referenced by alphabet-name-2 is a national
      *> collating sequence." -> OK  §2023:12.3.7.4 GR7
      *> N-NAT is FOR NATIONAL IS NATIVE, so its sequence is NATIONAL; the
      *> single word after IS is alphabet-name-1, so SR1 is violated. Every
      *> other element is legal (A-AN is declared but unused). National
      *> alphabets are 2002+, so the rule has no violating source at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C29C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-AN IS STANDARD-1
           ALPHABET N-NAT FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT UF ASSIGN TO "L1C29CI.DAT".
           SELECT GF ASSIGN TO "L1C29CO.DAT".
           SELECT SF ASSIGN TO "L1C29CS.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  UF.
       01  UF-REC PIC X(4).
       FD  GF.
       01  GF-REC PIC X(4).
       SD  SF.
       01  SR.
           05 SK PIC X(1).
           05 SV PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SF ON ASCENDING KEY SK
               COLLATING SEQUENCE IS N-NAT
               USING UF
               GIVING GF.
           STOP RUN.
*>--- test
*> id: pb1139-sort-giving-same-area
*> rules: [SR-14.9.40.3-10]
*> portable: unverified
*>---
      *> kb/Work PB1139 - TWO GIVING FILES OF ONE SORT IN THE SAME SAME AREA CLAUSE ARE REFUSED.
      *>   cite.py --check 14.9.40.3 "File-names associated with the GIVING phrase shall not be specified in the same
      *>     SAME AREA clause." -> OK §2023:14.9.40.3 SR10
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139H.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139H.tmp".
           SELECT SW2 ASSIGN TO "PB1139Hs2.tmp".
           SELECT F1 ASSIGN TO "PB1139H1.dat".
           SELECT F2 ASSIGN TO "PB1139H2.dat".
           SELECT F3 ASSIGN TO "PB1139H3.dat".
       I-O-CONTROL.
           SAME AREA FOR F2 F3.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC X(4).
       SD SW2.
       01 SR2.
          05 SK2 PIC X(4).
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD F3.
       01 R3 PIC X(4).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SK USING F1 GIVING F2 F3
           STOP RUN.
*>--- test
*> id: message-tag-refused-sort-table-key
*> rules: [SR-14.9.40.3-14]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-3 - A TABLE SORT KEY OF CLASS MESSAGE-TAG IS REFUSED ON THE ORDERING GROUND.
      *>   cite.py --check 14.9.40.3 "Key data items shall not be of class boolean, object, or pointer." ->
      *>     OK §2023:14.9.40.3 SR14
      *>   cite.py --check 8.8.4.2.14 "An operand of class message-tag may be compared with another operand of class
      *>     message-tag." -> OK §2023:8.8.4.2.14
      *> SR14 c) lists only boolean, object and pointer, and a message tag is none of them; but a sort key is ORDERED
      *> and 8.8.4.2.14 defines the comparison of two message-tag operands as the equality of the messages' parties (no
      *> relational order, see message-tag-refused-relation-ordering), so the key has no ordering to sort by. TGT is a
      *> message tag under a strongly-typed table element (the placement 13.18.60.3 SR14 permits). Before the fix the
      *> program passed the binder and Roslyn refused the emitted C# (CS1503).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTSORTTK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB-T IS TYPEDEF STRONG.
          05 TE OCCURS 3.
             10 TGK PIC 9.
             10 TGT USAGE MESSAGE-TAG.
       01 V TYPE TB-T.
       PROCEDURE DIVISION.
       MAIN.
           SORT TE IN V ASCENDING KEY TGT IN V
           STOP RUN.
*>--- test
*> id: pb1173-sort-table-key-boolean
*> rules: [SR-14.9.40.3-14]
*> portable: unverified
*>---
      *> kb/Work PB1173 — A TABLE SORT KEY OF CLASS BOOLEAN IS REFUSED BY SR14 c).
      *>   cite.py --check 14.9.40.3 "Key data items shall not be of class boolean, object, or pointer." ->
      *>     OK §2023:14.9.40.3 SR14
      *> TB is PIC 1 USAGE BIT inside the table element TE. The Format-2 sort asked nothing of its keys' classes and
      *> compiled this clean. (USAGE BIT is a COBOL-2002 construct, as is the table format itself.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173TB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE OCCURS 3.
             10 TK PIC 9.
             10 TB PIC 1 USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           SORT TE ASCENDING KEY TB
           STOP RUN.
*>--- test
*> id: pb1173-sort-table-key-inner-occurs
*> rules: [SR-14.9.40.3-14]
*> portable: unverified
*>---
      *> kb/Work PB1173 — A TABLE SORT KEY UNDER AN INNER OCCURS IS REFUSED BY SR14 e).
      *>   cite.py --check 14.9.40.3 "If the data item identified by a key data-name is subordinate to data-name-2, it
      *>     shall not be described with an OCCURS clause, and it shall not be subordinate to an entry that is also
      *>     subordinate to data-name-2 and contains an OCCURS clause" -> OK §2023:14.9.40.3 SR14e
      *> TIN is described with its own OCCURS inside the table element TE, so it cannot be a key of the sort of TE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173TI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE OCCURS 3.
             10 TK PIC 9.
             10 TIN PIC X OCCURS 2.
       PROCEDURE DIVISION.
       MAIN.
           SORT TE ASCENDING KEY TIN
           STOP RUN.
*>--- test
*> id: pb1173-sort-table-key-outside-table
*> rules: [SR-14.9.40.3-14]
*> portable: unverified
*>---
      *> kb/Work PB1173 — A TABLE SORT KEY MUST BE THE TABLE OR SUBORDINATE TO IT.
      *>   cite.py --check 14.9.40.3 "The data item identified by a key data-name shall be the same as, or subordinate
      *>     to, the data item referenced by data-name-2." -> OK §2023:14.9.40.3 SR14a
      *> OTHER-K is a separate item outside the table TE, so it is not a key of the sort of TE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173TO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE OCCURS 3.
             10 TK PIC 9.
       01 OTHER-K PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           SORT TE ASCENDING KEY OTHER-K
           STOP RUN.
*>--- test
*> id: pb1173-sort-table-key-subscripted
*> rules: [SR-14.9.40.3-14]
*> portable: unverified
*>---
      *> kb/Work PB1173 — A TABLE SORT KEY IS NOT SUBSCRIPTED.
      *>   cite.py --check 14.9.40.3 "Key data names shall not be subscripted." -> OK §2023:14.9.40.3 SR14b
      *> `SORT TE ASCENDING KEY TK(1)` used to sort exactly as `KEY TK` — the written subscript was dropped without a
      *> word (DataBinder.KeyReference kept the qualifiers only). It is refused by the one data-name-n shape screen
      *> (COBOL2024), which says the key is written with a subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173TS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE OCCURS 3.
             10 TK PIC 9.
             10 TV PIC X.
       PROCEDURE DIVISION.
       MAIN.
           SORT TE ASCENDING KEY TK(1)
           STOP RUN.
*>--- test
*> id: pb1173-sort-table-key-variable-group
*> rules: [SR-14.9.40.3-14]
*> portable: unverified
*>---
      *> kb/Work PB1173 — A TABLE SORT KEY THAT IS A VARIABLE-LENGTH GROUP IS REFUSED BY SR14 d).
      *>   cite.py --check 14.9.40.3 "A key data item shall not reference a variable-length group or an
      *>     occurs-depending group item." -> OK §2023:14.9.40.3 SR14
      *> VG holds only a PIC X DYNAMIC LENGTH item (COBOL-2014), which makes it a variable-length group
      *> (§2023:8.5.1.12.1). The Format-2 sort used to compile this clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173TV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 VE OCCURS 3.
             10 VG.
                15 VD PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           SORT VE ASCENDING KEY VG
           STOP RUN.
*>--- test
*> id: pb846-sort-table-no-key-anywhere
*> rules: [SR-14.9.40.3-15]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:14.9.40.3 SR15 - "The KEY phrase may be omitted only if the description of the table
      *> referenced by data-name-2 contains a KEY phrase." TE's OCCURS clause has no KEY phrase and the SORT
      *> statement omits its own, so neither source can supply GR21's sequence. kb/Work PB846: the omission is
      *> a named syntax-rule diagnostic, not the parse error it was while the grammar required the phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB846N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 TE OCCURS 5 INDEXED BY IX.
             10 TK PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           SORT TE
           STOP RUN.
*>--- test
*> id: l1c29-sort-collating-national-utf8
*> rules: [SR-14.9.40.3-2]
*> portable: unverified
*>---
      *> ISO §2023:14.9.40.3 SR2 — alphabet-name-2 is a UTF-8 alphabet (no collating sequence)
      *> Rule: "Alphabet-name-2 shall reference an alphabet that defines a
      *> national collating sequence."
      *> cite.py --check 14.9.40.3 "Alphabet-name-2 shall reference an
      *>   alphabet that defines a national collating sequence"
      *>   -> OK  §2023:14.9.40.3 SR2  (Syntax rules)
      *> §2023:12.3.7.4 GR7 Table 6 (cite.py --check 12.3.7.4 "indicates for
      *> each operand of the ALPHABET clause whether the alphabet-name
      *> references a coded character set, a collating sequence, or both"
      *> -> OK  §2023:12.3.7.4 GR7): UTF-8 has NO Y in the collating-sequence
      *> column, so N-U8 defines no collating sequence at all -> SR2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C29F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET N-U8 FOR NATIONAL IS UTF-8.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT UF ASSIGN TO "L1C29FI.DAT".
           SELECT GF ASSIGN TO "L1C29FO.DAT".
           SELECT SF ASSIGN TO "L1C29FS.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  UF.
       01  UF-REC PIC X(4).
       FD  GF.
       01  GF-REC PIC X(4).
       SD  SF.
       01  SR.
           05 SK PIC X(1).
           05 SV PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SF ON ASCENDING KEY SK
               COLLATING SEQUENCE FOR NATIONAL IS N-U8
               USING UF
               GIVING GF.
           STOP RUN.
*>--- test
*> id: l1c29-sort-collating-slot2-alphanumeric
*> rules: [SR-14.9.40.3-2]
*> portable: unverified
*>---
      *> ISO §2023:14.9.40.3 SR2 — alphabet-name-2 names an ALPHANUMERIC alphabet
      *> Rule: "Alphabet-name-2 shall reference an alphabet that defines a
      *> national collating sequence."
      *> cite.py --check 14.9.40.3 "Alphabet-name-2 shall reference an
      *>   alphabet that defines a national collating sequence"
      *>   -> OK  §2023:14.9.40.3 SR2  (Syntax rules)
      *> A-REV has no FOR NATIONAL phrase, so by §2023:12.3.7.4 GR7a its
      *> sequence is alphanumeric; as the SECOND word after IS it is
      *> alphabet-name-2, violating SR2. alphabet-name-1 (A-AN) is legal.
      *> alphabet-name-2 exists from 2002 (pb678-sort-collating-for-forms-at-85
      *> pins its 85 gate), so reject-at starts at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C29E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-AN IS STANDARD-1
           ALPHABET A-REV IS "ZYX".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT UF ASSIGN TO "L1C29EI.DAT".
           SELECT GF ASSIGN TO "L1C29EO.DAT".
           SELECT SF ASSIGN TO "L1C29ES.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  UF.
       01  UF-REC PIC X(4).
       FD  GF.
       01  GF-REC PIC X(4).
       SD  SF.
       01  SR.
           05 SK PIC X(1).
           05 SV PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SF ON ASCENDING KEY SK
               COLLATING SEQUENCE IS A-AN A-REV
               USING UF
               GIVING GF.
           STOP RUN.
*>--- test
*> id: pb1139-sort-in-declarative
*> rules: [SR-14.9.40.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1139 - A FILE SORT IN A DECLARATIVE PROCEDURE IS REFUSED.
      *>   cite.py --check 14.9.40.3 "A SORT statement shall not appear in imperative-statement-1 of an
      *>     exception-checking PERFORM statement, in an input or output procedure, or in a declarative procedure."
      *>     -> OK §2023:14.9.40.3 SR3
      *> No binder asked whether the bind position was inside a declarative, so the statement compiled clean at
      *> every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139A.tmp".
           SELECT SW2 ASSIGN TO "PB1139As2.tmp".
           SELECT F1 ASSIGN TO "PB1139A1.dat".
           SELECT F2 ASSIGN TO "PB1139A2.dat".
           SELECT F3 ASSIGN TO "PB1139A3.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC X(4).
       SD SW2.
       01 SR2.
          05 SK2 PIC X(4).
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD F3.
       01 R3 PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F3.
       D1P.
           SORT SW ASCENDING KEY SK USING F1 GIVING F2.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           STOP RUN.
