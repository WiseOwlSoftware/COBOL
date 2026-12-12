      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4305-relative-key-clause-alone-at-85
      *> rules: [FMT-12.4.5.13.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - the edition half of
      *>   pb4305_relative_key_clause_alone_2002. COBOL-85 wrote
      *>   RELATIVE KEY as a phrase of the ACCESS MODE clause (2002
      *>   Annex F.2 item 112). Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305NRK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB4305RK"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
      *>--- test
      *> id: pb4305_relative_key_clause_alone_2002
      *> rules: [FMT-12.4.5.13.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - 12.4.5.13.2 prints the RELATIVE KEY clause as
      *>   a clause of its own, and no rule ties it to the ACCESS MODE
      *>   clause (2002 Annex F.2 item 112: "A RELATIVE KEY clause may
      *>   be specified by itself in a file control entry"). The entry
      *>   writes it with no ACCESS MODE clause. Expected: "OK" (the
      *>   program translates and runs). It fails if the clause is
      *>   refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305RK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB4305RK"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB4305RK.
      *>--- test
      *> id: l1_read_relative_key_moved
      *> rules: [GR-12.4.5.13.4-2, GR-14.9.30.4-25]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.30.4 GR25 — "For a relative file, if the RELATIVE KEY
      *> clause is specified for file-name-1, the execution of a READ
      *> statement moves the relative record number of the record made
      *> available to the relative key data item according to the rules
      *> for the MOVE statement."
      *> The key item is clobbered with 9999 before EVERY read, so the
      *> value printed after each one can only have come from the store
      *> GR25 mandates; K1/K2/K3 must be 0001/0002/0003.
      *> K4 is the at end read.  GR25's subject is "the record MADE
      *> AVAILABLE" and GR24 makes an at end execution unsuccessful, so
      *> no record is made available and no store is owed: the key item
      *> must still read 9999.  An implementation that stored the file
      *> position indicator unconditionally would print 0003 there.
      *> GR25 is a FORMAT 1 rule (it sits under the Format-1 heading
      *> with GR19-GR27); the Format-2 random read makes the key item
      *> the SOURCE instead (GR29), so every read below is sequential.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RD25A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1rd25a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-K
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       01 WS-K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE 1 TO WS-K.
           MOVE "R001" TO F-REC.
           WRITE F-REC.
           MOVE 2 TO WS-K.
           MOVE "R002" TO F-REC.
           WRITE F-REC.
           MOVE 3 TO WS-K.
           MOVE "R003" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT F.
           MOVE 9999 TO WS-K.
           READ F NEXT AT END DISPLAY "K1-ATEND" END-READ.
           DISPLAY "K1=" F-ST " " WS-K " " F-REC.
           MOVE 9999 TO WS-K.
           READ F NEXT AT END DISPLAY "K2-ATEND" END-READ.
           DISPLAY "K2=" F-ST " " WS-K " " F-REC.
           MOVE 9999 TO WS-K.
           READ F NEXT AT END DISPLAY "K3-ATEND" END-READ.
           DISPLAY "K3=" F-ST " " WS-K " " F-REC.
      *> The at end read makes no record available: no store is owed.
           MOVE 9999 TO WS-K.
           READ F NEXT AT END DISPLAY "K4-ATEND=" F-ST END-READ.
           DISPLAY "K4=" F-ST " " WS-K.
           CLOSE F.
           GOBACK.
       END PROGRAM L1RD25A.
      *>--- test
      *> id: pb5801_relative_key_level66
      *> rules: [SR-12.4.5.13.3-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5801. §2023:12.4.5.13.3 SR2: "Data-name-1 shall
      *>   reference an unsigned integer data item whose description does
      *>   not contain the picture symbol 'P'". K66 RENAMES the PIC 9(3)
      *>   item G-K and has its attributes (§2023:13.18.45.4 GR1): legal.
      *> DERIVATION. The two WRITEs place THREE at record 3 and ONE at
      *>   record 1, the value of the relative key each time. A random
      *>   READ with K66 = 3 makes THREE available. §2023:14.9.30.4 GR25:
      *>   the READ "moves the relative record number of the record made
      *>   available" to the relative key data item: the sequential READs
      *>   give 001 ONE, then 003 THREE, seen in G-K.
      *> Fails if the compiler ends with an exception (it did, kb/Work
      *>   PB5801), or the key is read from or stored into anywhere but
      *>   G-K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5801K2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO P5801K2
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K66.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(5).
       WORKING-STORAGE SECTION.
       01  G1.
           02  G-K PIC 9(3).
       66  K66 RENAMES G-K.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE 3 TO K66.
           MOVE "THREE" TO R1.
           WRITE R1 INVALID KEY DISPLAY "INV 3".
           MOVE 1 TO G-K.
           MOVE "ONE" TO R1.
           WRITE R1 INVALID KEY DISPLAY "INV 1".
           CLOSE F1.
           OPEN INPUT F1.
           MOVE 3 TO K66.
           READ F1 INVALID KEY DISPLAY "NF 3".
           DISPLAY "RANDOM " R1.
           CLOSE F1.
           OPEN INPUT F1.
           MOVE 0 TO G-K.
           READ F1 NEXT RECORD AT END DISPLAY "EOF".
           DISPLAY "NEXT " G-K " " R1.
           READ F1 NEXT RECORD AT END DISPLAY "EOF".
           DISPLAY "NEXT " K66 " " R1.
           CLOSE F1.
           GOBACK.
       END PROGRAM PB5801K2.
      *>--- test
      *> id: pb699-relative-key-not-unsigned-integer
      *> rules: [SR-12.4.5.13.3-2]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 12.4.5.13.3 SR2 - "Data-name-1 shall reference an unsigned integer data item whose
      *> description does not contain the picture symbol 'P'." A SIGNED item is not an unsigned one, and a
      *> relative record number is "an integer value greater than zero" (12.4.5.10.3 GR4). Entry-only, and
      *> the citation is repaired from the old site's "12.4.5.13 SR2" (kb/Work PB699).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P699LKN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "p699lkn.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-RK.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 RL-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-RK PIC S9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT RLF
           CLOSE RLF
           STOP RUN.
      *>--- test
      *> id: pb699-relative-key-in-record-entry-only
      *> rules: [SR-12.4.5.13.3-3]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 12.4.5.13.3 SR3 - "Data-name-1 shall not be defined in a record description entry
      *> subordinate to the associated file-name." The relative key holds the record number the next I-O
      *> statement is to use, so an item inside the record area would be overwritten by every READ.
      *> Entry-only (kb/Work PB699); the citation is repaired here too - the old site said "12.4.5.13 SR3".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P699LKI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "p699lki.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RL-RK.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 RL-REC.
          05 RL-RK PIC 9(4).
          05 RL-FILLER PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT RLF
           CLOSE RLF
           STOP RUN.
