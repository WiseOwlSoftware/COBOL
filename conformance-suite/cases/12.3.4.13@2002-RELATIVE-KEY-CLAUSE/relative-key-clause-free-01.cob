*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5602-relative-key-subscript-not-literal
*> rules: [2002-SR-12.3.4.13.2-1]
*> portable: unverified
*>---
      *> kb/Work PB5602 - the RELATIVE KEY subscript is a data-name, not an integer literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5602N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5602-relative-key-subscript-not-literal.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK(WS-I)
               FILE STATUS IS FS(1).
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       WORKING-STORAGE SECTION.
       01 RKT.
          05 RK PIC 9(2) OCCURS 3.
       01 FST.
          05 FS PIC XX OCCURS 2.
       01 WS-I   PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           CLOSE F1
           STOP RUN.
*>--- test
*> id: pb5602-relative-key-subscripted-refused
*> rules: [2002-SR-12.3.4.13.2-1]
*> portable: unverified
*>---
      *> kb/Work PB5602 - the subscripted RELATIVE KEY and FILE STATUS operands of COBOL-2002 are refused at the other
      *> editions: §2014:12.4.4.12.2 SR1 ("Data-name-1 shall not be subscripted"), and COBOL-85 keeps its own reading
      *> of data-name-n.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5602N6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5602-relative-key-subscripted-refused.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK(2)
               FILE STATUS IS FS(1).
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       WORKING-STORAGE SECTION.
       01 RKT.
          05 RK PIC 9(2) OCCURS 3.
       01 FST.
          05 FS PIC XX OCCURS 2.
       01 WS-I   PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           CLOSE F1
           STOP RUN.
*>--- test
*> id: pb6860-external-relative-key-occurrence-other-item-2002
*> rules: [2002-SR-12.3.4.13.2-1]
*> portable: unverified
*>---
      *> kb/Work PB6860. As the same-item case, but PB6860N2B's key RRN lies at characters 1-4 of EXT-K while PB6860N2A's EXT-T(2)
      *> lies at characters 5-8: two storage places, so the RELATIVE KEY items are not the same external data item
      *> (§1985:VIII.2.4.4 GR8) and the program is refused COBOL1575 at 2002, where the subscripted key is itself legal (§2002:5.1.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6860N2A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6860n2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS EXT-T(2).
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-K IS EXTERNAL.
           05  EXT-T PIC 9(4) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXT-REL.
           MOVE 2 TO EXT-T(2).
           MOVE "SECOND-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW2".
           CLOSE EXT-REL.
           CALL "PB6860N2B".
           STOP RUN.
       END PROGRAM PB6860N2A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6860N2B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6860n2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RRN.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-K IS EXTERNAL.
           05  RRN PIC 9(4).
           05  FILLER PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT EXT-REL.
           MOVE 2 TO RRN.
           READ EXT-REL INVALID KEY
               DISPLAY "NOREC".
           CLOSE EXT-REL.
           EXIT PROGRAM.
       END PROGRAM PB6860N2B.
*>--- test
*> id: pb6860-external-relative-key-occurrence-same-item-2002
*> rules: [2002-SR-12.3.4.13.2-1]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB6860. §2002:5.1.3 reads the RELATIVE KEY data-name-n as "User-defined word, including qualification and
      *> subscription if needed" (§2002:12.3.4.13.2 SR1 adds only that it may be qualified), so EXT-T(2) is the table element at
      *> characters 5-8 of the external record EXT-K. PB6860N1B names those same characters RRN, with no subscript: one external
      *> data item (§1985:VIII.2.4.4 GR8), so the program is accepted: the occurrence is no part of the identity, the offset
      *> places it. N1A writes records 2 and 3, N1B reads 3 and prints B[THIRD-REC ] KEY[   3].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6860N1A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6860n1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS EXT-T(2).
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-K IS EXTERNAL.
           05  EXT-T PIC 9(4) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXT-REL.
           MOVE 2 TO EXT-T(2).
           MOVE "SECOND-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW2".
           MOVE 3 TO EXT-T(2).
           MOVE "THIRD-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW3".
           CLOSE EXT-REL.
           CALL "PB6860N1B".
           STOP RUN.
       END PROGRAM PB6860N1A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6860N1B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6860n1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RRN.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-K IS EXTERNAL.
           05  FILLER PIC X(4).
           05  RRN PIC 9(4).
       01  KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT EXT-REL.
           MOVE 3 TO RRN.
           READ EXT-REL INVALID KEY
               DISPLAY "NOREC".
           MOVE RRN TO KEY-E
           DISPLAY "B[" EXT-REC "] KEY[" KEY-E "]".
           CLOSE EXT-REL.
           EXIT PROGRAM.
       END PROGRAM PB6860N1B.
*>--- test
*> id: pb5602-relative-key-file-status-subscripted-2002
*> rules: [2002-SR-12.3.4.13.2-1, 2002-SR-12.3.4.13.2-3, 2002-SR-12.3.4.7.2-1, 2002-GR-14.8.29.3-22, 2002-GR-14.8.33.3-20, 2002-SR-14.8.37.2-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB5602 - at COBOL-2002 the RELATIVE KEY and FILE STATUS clauses take a subscripted data-name.
      *> §2002:12.3.4.13.2 SR1 ("Data-name-1 may be qualified.") and §2002:12.3.4.7.2 SR1 say only that the
      *> operand may be qualified, and §2002:5.1.3 lists "User-defined word, including qualification and
      *> subscription if needed" as what a data-name-n operand is; a table element is referenced by its
      *> subscripts (§2002:8.4.1.2.2 SR5). §2014 added "shall not be subscripted". The subscripts are integer
      *> literals (docs/conformance, D-CLAUSE-SUBSCRIPT).
      *>
      *> The relative key is RK(2), the file status FS(1): the other occurrences must stay untouched.
      *> §2002:14.8.29.3 GR22: "For a relative file, if the RELATIVE KEY clause is specified for file-name-1,
      *> the execution of a READ statement moves the relative record number of the record made available
      *> to the relative key data item according to the rules for the MOVE statement."
      *> cite.py: OK  §2002:14.8.29.3 GR22
      *>
      *> Derived: two records are written at relative record numbers 7 and 9 (RK(2) names the slot of
      *> each WRITE of a file in dynamic access). A sequential READ NEXT makes record 7 available and
      *> moves 7 to RK(2) (PIC 9(2): "07"); the I-O status "00" goes to FS(1). RK(1) and RK(3) were set
      *> to zero and FS(2) to "ZZ" beforehand, and a status or key that landed in the wrong occurrence
      *> would show there. The second READ NEXT makes record 9 available. A random READ with RK(2) = 7
      *> reads the record at slot 7. A random READ at 8 finds no record: invalid key, status "23". START KEY IS
      *> GREATER THAN RK(2) with RK(2) = 8 positions on the first record whose relative record number is greater
      *> (§2002:14.8.37.2 SR5: for a relative file data-name-1 shall be the data item of the RELATIVE KEY clause, here
      *> the occurrence RK(2)), so the next READ NEXT makes record 9 available and moves 9 to RK(2).
      *> §2002:14.8.33.3 GR20: for a file in dynamic access "the operating environment logically replaces the record
      *> identified by the relative key data item": with RK(2) = 9 a REWRITE of "YYY" replaces record 9 ("00"), a
      *> READ at 9 then returns "YYY" and a READ at 7 still returns "AAA" (the other occurrences of RK stay zero).
      *> cite.py: OK  §2002:14.8.33.3 GR20
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5602B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5602-relative-key-subscripted-2002.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK(2)
               FILE STATUS IS FS(1).
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       WORKING-STORAGE SECTION.
       01 RKT.
          05 RK PIC 9(2) OCCURS 3.
       01 FST.
          05 FS PIC XX OCCURS 2.
       PROCEDURE DIVISION.
           MOVE "ZZ" TO FS(2)
           MOVE 0 TO RK(1) RK(3)
           OPEN OUTPUT F1
           MOVE 7 TO RK(2)
           MOVE "AAA" TO R1
           WRITE R1
           MOVE 9 TO RK(2)
           MOVE "BBB" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           READ F1 NEXT
           DISPLAY "FS=" FS(1) " FS2=" FS(2) " RK=" RK(1) RK(2) RK(3) " R=" R1
           READ F1 NEXT
           DISPLAY "FS=" FS(1) " RK=" RK(1) RK(2) RK(3) " R=" R1
           MOVE 7 TO RK(2)
           READ F1
           DISPLAY "FS=" FS(1) " RK=" RK(1) RK(2) RK(3) " R=" R1
           MOVE 8 TO RK(2)
           READ F1
           DISPLAY "FS=" FS(1) " FS2=" FS(2)
           MOVE 8 TO RK(2)
           START F1 KEY IS GREATER THAN RK(2)
           DISPLAY "S FS=" FS(1)
           READ F1 NEXT
           DISPLAY "FS=" FS(1) " RK=" RK(1) RK(2) RK(3) " R=" R1
           CLOSE F1
           OPEN I-O F1
           MOVE 9 TO RK(2)
           MOVE "YYY" TO R1
           REWRITE R1
           DISPLAY "RW FS=" FS(1)
           MOVE 9 TO RK(2)
           READ F1
           DISPLAY "FS=" FS(1) " R=" R1
           MOVE 7 TO RK(2)
           READ F1
           DISPLAY "FS=" FS(1) " R=" R1
           CLOSE F1
           GOBACK.
END PROGRAM PB5602B.
