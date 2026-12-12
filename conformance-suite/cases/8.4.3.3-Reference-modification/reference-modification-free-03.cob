*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb6304-inline-invocation-ref-mod-twice
*> rules: [SR-8.4.3.3.3-3]
*> portable: unverified
*>---
      *> kb/Work PB6304. ISO 8.4.3.3.3 SR3: "Identifier-1 shall not be a reference-modification format identifier."
      *> (cite.py OK). The inline method invocation is an identifier (8.4.3.1.2 Format 4) and a reference modifier
      *> applies to it (8.4.3.1.4 GR1g); a second modifier would make identifier-1 the reference-modified item the
      *> first made, as W (1:5) (2:2) over a data item is refused (COBOL1630). The inline path applied each modifier
      *> in turn and compiled this clean.
      *> WHY THE LEG FAILS. A binder that reads every written modifier in turn accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6304TWICE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB6304ACCB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE PB6304ACCB.
       01 W3 PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB6304ACCB "NEW" RETURNING A1.
           MOVE A1 :: "GETNAME" (1:5) (2:2) TO W3.
           STOP RUN.
       END PROGRAM PB6304TWICE.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB6304ACCB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NAME PIC X(8).
       PROCEDURE DIVISION RETURNING LK-NAME.
       MAIN.
           MOVE "ACCOUNT" TO LK-NAME.
       END METHOD GETNAME.
       END OBJECT.
       END CLASS PB6304ACCB.
*>--- test
*> id: pb8-refmod-of-refmod-data
*> rules: [SR-8.4.3.3.3-3]
*> portable: unverified
*>---
      *> ISO 8.4.3.3.3 SR3 on a DATA REFERENCE - the sibling PB8's sweep found (CLAUDE.md rule 4). This
      *> COMPILED CLEAN and silently returned A(2:2): dataReferenceSuffix* admits unlimited ref-mods and the
      *> resolver kept only the first of each carrier, with the DEFAULT-mode form outranking the SUBSCRIPT-mode
      *> one, so the SECOND modifier won. Neither the composition nor the rejection the standard requires.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8NEGSR3D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(10) VALUE "ABCDEFGHIJ".
       01 T PIC X(2).
       PROCEDURE DIVISION.
           MOVE A (3:4)(2:2) TO T
           STOP RUN.
*>--- test
*> id: pb8-refmod-of-refmod-function
*> rules: [SR-8.4.3.3.3-3]
*> portable: unverified
*>---
      *> ISO 8.4.3.3.3 SR3: "Identifier-1 shall not be a reference-modification format identifier." A ref-mod
      *> result is a NEW unique data item (8.4.3.3.4 GR5), so a second modifier has no defined base to count
      *> from. Enforced in the BINDER, not by the grammar's arity, so the function and data-reference sides
      *> report the same rule - see pb8-refmod-of-refmod-data.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8NEGSR3F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(2).
       PROCEDURE DIVISION.
           MOVE FUNCTION UPPER-CASE("abcdefgh") (1:4)(1:2) TO T
           STOP RUN.
*>--- test
*> id: pb1457-search-all-and-key-refmod
*> rules: [SR-8.4.3.3.3-5]
*> portable: unverified
*>---
*> kb/Work PB1457 - the AND phrase repeats data-name-2 (ISO 14.9.37.2 Format 2), and 14.9.37.3 SR8 speaks of "all
*> repetitions of data-name-2", so the 8.4.3.3.3 NOTE (no reference-modification where data-name-n is written)
*> reaches every conjunct, not only the first WHEN operand. TL (IX) (1:2) used to key on all of TL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1457N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T OCCURS 3 TIMES ASCENDING KEY IS TK TL INDEXED BY IX.
             10 TK PIC X(3).
             10 TL PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL T
               AT END DISPLAY "E"
               WHEN TK (IX) = "ABC"
                AND TL (IX) (1:2) = "AB"
                   DISPLAY "X"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb1457-search-all-key-refmod
*> rules: [SR-8.4.3.3.3-5]
*> portable: unverified
*>---
*> kb/Work PB1457 - ISO 14.9.37.2 Format 2 prints `WHEN data-name-1 IS EQUAL TO ...`, and 8.4.3.3.3's NOTE says
*> "where data-name-n is used in a general format or syntax rule, then reference-modification is not permitted".
*> SearchAllFormat2Rules.CheckKeySide resolved the written reference to the base item TK and never looked at the
*> (1:2): the program compiled clean and searched on the whole key. 14.9.37.3 SR8 REQUIRES the index-name subscript
*> on this operand, so only the reference-modifier arm of the data-name-n screen applies.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1457N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T OCCURS 3 TIMES ASCENDING KEY IS TK INDEXED BY IX.
             10 TK PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO TK (1).
           MOVE "BCD" TO TK (2).
           MOVE "CDE" TO TK (3).
           SEARCH ALL T
               AT END DISPLAY "E"
               WHEN TK (IX) (1:2) = "AB"
                   DISPLAY "X"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb481-sort-key-refmod
*> rules: [SR-8.4.3.3.3-5]
*> portable: unverified
*>---
*> kb/Work PB481 - ISO 14.9.40.2 Format 1 prints KEY { data-name-1 } ..., and 8.4.3.3.3's NOTE forbids a
*> reference-modifier where a general format prints data-name-n. The key used to reach the reference resolver,
*> which answered with the base item S-KEY and dropped the (1:3): the file was sorted on all six characters, a
*> silent wrong answer. MERGE (14.9.24.2) prints the same phrase and takes the same screen.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB481N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF  ASSIGN TO "pb481n2.tmp".
           SELECT IF1 ASSIGN TO "pb481n2.in".
           SELECT OF1 ASSIGN TO "pb481n2.out".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 S-REC.
          05 S-KEY PIC X(6).
       FD IF1.
       01 I-REC PIC X(6).
       FD OF1.
       01 O-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SF ON ASCENDING KEY S-KEY(1:3)
               USING IF1 GIVING OF1.
           STOP RUN.
*>--- test
*> id: pb2511-sort-table-subject-refmod
*> rules: [SR-8.4.3.3.3-5, SR-14.9.40.3-13]
*> portable: unverified
*>---
      *> THE FORMAT 2 SORT SUBJECT IS data-name-2, NEVER AN IDENTIFIER
      *> (kb/Work PB2511). ISO/IEC 1989:2023 14.9.40.2 Format 2 prints
      *> SORT data-name-2 and 14.9.40.3 SR13 admits only subscripting
      *> ("Subscripting shall be specified in accordance with 8.4.2.3");
      *> 8.4.3.3.3 NOTE: "where data-name-n is used in a general format or
      *> syntax rule, then reference-modification is not permitted". Each
      *> SORT below writes a reference modifier on the subject: on a plain
      *> table, on a table whose enclosing table is subscripted, with no
      *> length, and on a group element. Every one used to compile and sort
      *> the WHOLE table as if the modifier were not written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2511RM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 TE OCCURS 4 TIMES PIC 9.
       01 T2.
          05 ROW OCCURS 2 TIMES.
             10 NE OCCURS 3 TIMES PIC 9.
       01 T6.
          05 BLK OCCURS 3 TIMES.
             10 KK PIC XX.
             10 VV PIC X.
       PROCEDURE DIVISION.
           MOVE "3142" TO T1
           MOVE "321654" TO T2
           MOVE "c2Xa3Yb1Z" TO T6
           SORT TE(1:2) ASCENDING KEY
           SORT NE(2)(1:1) ASCENDING KEY
           SORT TE(2:) ASCENDING KEY
           SORT BLK(1:3) ASCENDING KEY
           DISPLAY T1 " " T2 " " T6
           STOP RUN.
