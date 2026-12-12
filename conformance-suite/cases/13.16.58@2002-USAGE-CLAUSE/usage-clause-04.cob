      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2002-usage-bit-inherited-pic-x
      *> rules: [2002-SR-13.16.58.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR4 - "a USAGE clause specifying BIT shall be
      *> specified only with a picture character-string that describes a
      *> boolean data item", written on the item or on a group above it.
      *> BA below writes no USAGE; it inherits BIT from group G, and its
      *> PICTURE X describes an alphanumeric item, so the entry is refused.
      *> The written form is refused by cases/13.18.60-USAGE/bit-usage-
      *> numeric-pic; BB PIC 1 is the boolean control and is not diagnosed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE BIT.
           05 BB PIC 1.
           05 BA PIC X.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-usage-cd-comp-abbreviation
      *> rules: [2002-SR-13.16.58.2-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR5 - "COMP is an abbreviation for
      *> COMPUTATIONAL." C1 (USAGE COMP) and C2 (USAGE COMPUTATIONAL)
      *> are otherwise identical, PIC S9(4) VALUE -12, and sit in a
      *> record description entry under an output CD (§2002:A.1.1.2: "A
      *> record description consists of a set of data description
      *> entries"); the record is the CD's only record, so it may hold
      *> VALUE clauses (§2002:A.1.2.2 SR9). Being one usage, the two
      *> items have one representation, whatever the implementor chose:
      *> equal BYTE-LENGTH ("LEN SAME") and, in the groups G1 and G2
      *> that each hold one of them, equal bytes ("IMAGE SAME"), both at
      *> the initial value and after ADD 7 to each. -12 + 7 is -5, which
      *> the edited item PIC -9(4) shows as -0005 for each. Fails if
      *> either spelling is refused, or the two spellings give items of
      *> a different width, image or value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2USG04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E   PIC -9(4).
       01  L1  PIC 99.
       01  L2  PIC 99.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS TL
           STATUS KEY IS SK.
       01  CR.
           05 G1.
              10 C1 PIC S9(4) COMP VALUE -12.
           05 G2.
              10 C2 PIC S9(4) COMPUTATIONAL VALUE -12.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION BYTE-LENGTH(C1) TO L1
           MOVE FUNCTION BYTE-LENGTH(C2) TO L2
           IF L1 = L2
               DISPLAY "LEN SAME"
           ELSE
               DISPLAY "LEN DIFF"
           END-IF
           PERFORM SHOW-IMAGE
           ADD 7 TO C1 C2
           MOVE C1 TO E
           DISPLAY "C1=" E
           MOVE C2 TO E
           DISPLAY "C2=" E
           PERFORM SHOW-IMAGE
           GOBACK.
       SHOW-IMAGE.
           IF G1 = G2
               DISPLAY "IMAGE SAME"
           ELSE
               DISPLAY "IMAGE DIFF"
           END-IF.
       END PROGRAM G2USG04.
      *>--- test
      *> id: pb5604-output-cd-pointer-records
      *> rules: [2002-SR-13.16.58.2-7, 2002-SR-13.16.58.2-8, 2002-GR-13.16.58.3-15, 2002-GR-13.16.58.3-16, 2002-SR-14.8.3.2-3, 2002-SR-14.8.35.2-17, 2002-SR-14.8.35.2-20, 2002-SR-14.8.35.2-26, 2002-SR-14.8.35.2-27, 2002-SR-14.8.28.2-3]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB5604 - records after an OUTPUT CD are ordinary record
      *> description entries that implicitly redefine the CD's record
      *> area (2002 A.1.2.2 SR9), and 13.16.58.2 SR13 lets USAGE POINTER,
      *> PROGRAM-POINTER and OBJECT REFERENCE stand at level 1. Each such
      *> record is an item of its own usage (13.16.58.3 GR15 and GR16) and
      *> takes part in ALLOCATE, SET, CALL, INVOKE and RAISE like any
      *> other data item of that category. Expected output below is what
      *> those statements define: BX shows the four bytes BUF holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5604A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB5604K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BUF PIC X(4) VALUE "WXYZ".
       01 BX BASED.
          05 BXC PIC X(4).
       01 AX BASED.
          05 AXC PIC X(8).
       01 TARGET-OBJ USAGE OBJECT REFERENCE PB5604K.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 CP USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       01 OR1 USAGE OBJECT REFERENCE PB5604K.
       PROCEDURE DIVISION.
       MAIN.
           SET CP TO ADDRESS OF BUF.
           SET ADDRESS OF BX TO CP.
           DISPLAY "BX=" BXC.
           SET CP TO NULL.
           ALLOCATE AX RETURNING CP.
           IF CP NOT = NULL DISPLAY "ALLOC OK".
           SET ADDRESS OF AX TO CP.
           MOVE "ABCDEFGH" TO AXC.
           DISPLAY "AX=" AXC.
           SET PP TO ENTRY "PB5604S".
           CALL PP.
           INVOKE PB5604K "NEW" RETURNING OR1.
           SET TARGET-OBJ TO OR1.
           INVOKE OR1 "SAY".
           INVOKE TARGET-OBJ "SAY".
           RAISE OR1.
           SET CP TO LOCALE LC_ALL.
           SET LOCALE LC_ALL TO CP.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB5604A.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5604S.
       PROCEDURE DIVISION.
           DISPLAY "SUB CALLED".
           EXIT PROGRAM.
       END PROGRAM PB5604S.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB5604K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SAY".
       END METHOD SAY.
       END OBJECT.
       END CLASS PB5604K.
      *>--- test
      *> id: g2002-cd-index-data-item-contexts
      *> rules: [2002-SR-13.16.58.2-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> At 2002 the record description entries after a CD entry are
      *> ordinary data description entries (§2002:A.1.1.2), so IX, a
      *> USAGE INDEX item (§2002:13.16.58.3 GR9) of the CD record CR,
      *> is an index data item like one in working storage.
      *> §2002:13.16.58.2 SR9 - "An index data item may be referenced
      *>   explicitly only in a SEARCH or SET statement, a relation
      *>   condition, an intrinsic function argument, ..." IX is
      *>   referenced in three of the permitted contexts:
      *>   SET - X1 set to 3, IX set to X1, X1 reset to 1, X1 set to IX:
      *>     X1 is 3 again (line SET OK);
      *>   relation condition - IX = X1 holds (line REL OK);
      *>   SEARCH VARYING - §2002:14.8.34.2 SR3 admits an index data
      *>     item as identifier-2, and §2002:14.8.34.3 GR3b: "If
      *>     identifier-2 references an index data item, that data item
      *>     is incremented by the same amount as, and at the same time
      *>     as, the search index." From occurrence 1 the search stops
      *>     at E(3) = "C" (line FOUND C); X1 and IX each moved two
      *>     occurrences, so X2 set to IX is 3 (line VARY OK).
      *> It fails if a CD-record index data item is refused in these
      *> contexts, loses its value across SET, or is not varied.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UCD02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "ABCDE".
           05  E PIC X OCCURS 5 INDEXED BY X1 X2.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  CR.
           05  IX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN.
           SET X1 TO 3
           SET IX TO X1
           SET X1 TO 1
           SET X1 TO IX
           IF X1 = 3
               DISPLAY "SET OK"
           ELSE
               DISPLAY "SET BAD"
           END-IF
           IF IX = X1
               DISPLAY "REL OK"
           ELSE
               DISPLAY "REL BAD"
           END-IF
           SET X1 TO 1
           SET IX TO X1
           SEARCH E VARYING IX
               AT END DISPLAY "NOT FOUND"
               WHEN E (X1) = "C" DISPLAY "FOUND " E (X1)
           END-SEARCH
           SET X2 TO IX
           IF X2 = 3
               DISPLAY "VARY OK"
           ELSE
               DISPLAY "VARY BAD"
           END-IF
           GOBACK.
       END PROGRAM G2UCD02.
      *>--- test
      *> id: g2002-cd-index-data-item-move
      *> rules: [2002-SR-13.16.58.2-9]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR9 - "An index data item may be referenced
      *> explicitly only in a SEARCH or SET statement, a relation
      *> condition, an intrinsic function argument, ..." A MOVE
      *> statement is none of those contexts. IX is an index data item
      *> of the CD record CR (§2002:A.1.1.2, §2002:13.16.58.3 GR9), so
      *> MOVE IX is refused. This refusal stands beside the accepted
      *> witness g2002-cd-index-data-item-contexts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UCD08.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4).
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  CR.
           05  IX USAGE INDEX.
       PROCEDURE DIVISION.
           MOVE IX TO N.
           STOP RUN.
