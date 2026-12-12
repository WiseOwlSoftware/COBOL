*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5602-read-key-other-occurrence
*> rules: [2002-GR-12.3.4.12.3-3]
*> portable: unverified
*>---
      *> kb/Work PB5602 - K(1) is not the RECORD KEY: the key is K(2), so READ KEY IS K(1) names no key of the file
      *> (§2002:14.8.29.2 SR10).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5602M5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5602-read-key-other-occurrence.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K(2).
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
          05 T OCCURS 2.
             10 K PIC X(3).
             10 A PIC X(2).
       WORKING-STORAGE SECTION.
       01 WS-I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           OPEN INPUT F1
           MOVE "AAA" TO K(1)
           READ F1 KEY IS K(1)
           CLOSE F1
           STOP RUN.
*>--- test
*> id: pb5602-record-key-source-unsubscripted-table-element
*> rules: [2002-SR-12.3.4.12.2-2]
*> portable: unverified
*>---
      *> kb/Work PB5602 - a SOURCE operand that is a table element written with no subscript: each table element reference
      *> shall be subscripted (§2002:8.4.1.2.2 SR5), and the 2002 clause has no OCCURS ban of its own to refuse it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5602M6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5602-record-key-source-unsubscripted-table-element.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK SOURCE IS K.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
          05 K PIC X(3) OCCURS 2.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           CLOSE F1
           STOP RUN.
*>--- test
*> id: pb5602-record-key-subscript-not-literal
*> rules: [2002-SR-12.3.4.12.2-2]
*> portable: unverified
*>---
      *> kb/Work PB5602 - the RECORD KEY subscript is a data-name, not an integer literal: the key location would not
      *> be fixed (§2002:12.3.4.12.3 GR3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5602M1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5602-record-key-subscript-not-literal.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K(WS-I).
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
          05 T OCCURS 2.
             10 K PIC X(3).
             10 A PIC X(2).
       WORKING-STORAGE SECTION.
       01 WS-I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           CLOSE F1
           STOP RUN.
*>--- test
*> id: pb5602-record-key-subscript-out-of-range
*> rules: [2002-SR-12.3.4.12.2-2]
*> portable: unverified
*>---
      *> kb/Work PB5602 - the table has two occurrences: occurrence 3 of K does not exist (§2002:8.4.1.2.3 GR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5602M2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5602-record-key-subscript-out-of-range.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K(3).
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
          05 T OCCURS 2.
             10 K PIC X(3).
             10 A PIC X(2).
       WORKING-STORAGE SECTION.
       01 WS-I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           CLOSE F1
           STOP RUN.
*>--- test
*> id: pb5602-record-key-subscripted-refused
*> rules: [2002-SR-12.3.4.12.2-2]
*> portable: unverified
*>---
      *> kb/Work PB5602 - the subscripted RECORD KEY and ALTERNATE RECORD KEY operands of COBOL-2002 are refused at the
      *> other editions: §2014:12.4.4.11.2 SR1 ("Data-name-1 and data-name-2 shall not be subscripted"), and COBOL-85
      *> keeps its own reading of data-name-n.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5602M4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5602-record-key-subscripted-refused.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K(2)
               ALTERNATE RECORD KEY IS A(1) WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
          05 T OCCURS 2.
             10 K PIC X(3).
             10 A PIC X(2).
       WORKING-STORAGE SECTION.
       01 WS-I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           CLOSE F1
           STOP RUN.
*>--- test
*> id: pb5602-record-key-unsubscripted-table-element
*> rules: [2002-SR-12.3.4.12.2-2]
*> portable: unverified
*>---
      *> kb/Work PB5602 - K is a table element written with no subscript: each table element reference shall be
      *> subscripted (§2002:8.4.1.2.2 SR5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5602M3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5602-record-key-unsubscripted-table-element.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
          05 T OCCURS 2.
             10 K PIC X(3).
             10 A PIC X(2).
       WORKING-STORAGE SECTION.
       01 WS-I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           CLOSE F1
           STOP RUN.
*>--- test
*> id: pb5602-record-key-source-subscripted-2002
*> rules: [2002-SR-12.3.4.12.2-2, 2002-SR-12.3.4.12.2-5, 2002-GR-12.3.4.12.3-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB5602 - at COBOL-2002 the data-name-2 operands of a RECORD KEY ... SOURCE phrase take subscripts too.
      *> §2002:12.3.4.12.2 SR1 ("Data-name-1 and data-name-2 may be qualified") and §2002:5.1.3 (a data-name-n operand
      *> includes subscription); §2002:12.3.4.12.3 GR2: "Record-key-name-1 defines a record key consisting of the
      *> concatenation of all occurrences of data-name-2 in the order specified."
      *> cite.py: OK  §2002:12.3.4.12.3 GR2
      *>
      *> The key PK is K(2) followed by K(1): the records with K(1)/K(2) = BBB/MMM, CCC/MMM and AAA/ZZZ have the keys
      *> "MMMBBB", "MMMCCC" and "ZZZAAA", ascending in that order. The file is written in ACCESS MODE SEQUENTIAL, so
      *> each WRITE must carry a key greater than the last: all three complete "00" (a key of K(1) alone would end the
      *> third WRITE, AAA after CCC, with the sequence-error status "21"; a key of K(2) alone would end the second
      *> with "21" or the duplicate "22"). A sequential READ NEXT returns the records in key order, so K(1) reads BBB,
      *> CCC, AAA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5602E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5602-record-key-source-subscripted-2002.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS PK SOURCE IS K(2) K(1)
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
          05 K PIC X(3) OCCURS 2.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "BBB" TO K(1)
           MOVE "MMM" TO K(2)
           PERFORM W
           MOVE "CCC" TO K(1)
           MOVE "MMM" TO K(2)
           PERFORM W
           MOVE "AAA" TO K(1)
           MOVE "ZZZ" TO K(2)
           PERFORM W
           CLOSE F1
           OPEN INPUT F1
           READ F1 NEXT
           DISPLAY "N K1=" K(1) " FS=" FS
           READ F1 NEXT
           DISPLAY "N K1=" K(1) " FS=" FS
           READ F1 NEXT
           DISPLAY "N K1=" K(1) " FS=" FS
           CLOSE F1
           GOBACK.
       W.
           WRITE R1
           DISPLAY "W FS=" FS.
END PROGRAM PB5602E.
*>--- test
*> id: pb5602-indexed-keys-subscripted-2002
*> rules: [2002-SR-12.3.4.12.2-2, 2002-SR-12.3.4.12.2-5, 2002-GR-12.3.4.12.3-3, 2002-SR-12.3.4.5.2-2, 2002-SR-12.3.4.5.2-6, 2002-SR-12.3.4.7.2-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB5602 - at COBOL-2002 the RECORD KEY and ALTERNATE RECORD KEY clauses take a subscripted data-name.
      *> §2002:12.3.4.12.2 SR1 ("Data-name-1 and data-name-2 may be qualified") and §2002:12.3.4.5.2 SR1 say only that
      *> the operand may be qualified; §2002:5.1.3 makes a data-name-n operand a "User-defined word, including
      *> qualification and subscription if needed", and a table element is referenced by its subscripts
      *> (§2002:8.4.1.2.2 SR5). §2014 added "Data-name-1 and data-name-2 shall not be subscripted". The subscripts are
      *> integer literals (docs/conformance, D-CLAUSE-SUBSCRIPT): a key's location is fixed
      *> (§2002:12.3.4.12.3 GR3 "their relative location within a record shall be the same as that used when the file
      *> was created"), and the key of occurrence 2 is not the key of occurrence 1.
      *>
      *> The record is two occurrences of a 5-byte entry (key X(3) and alternate X(2)). The prime key is K(2), bytes
      *> 6..8; the alternate key, with duplicates, is A(1), bytes 4..5. Three records are written:
      *>   r1  K(1)=AAA A(1)=QQ  K(2)=ZZZ A(2)=RR
      *>   r2  K(1)=BBB A(1)=QQ  K(2)=MMM A(2)=SS
      *>   r3  K(1)=CCC A(1)=PP  K(2)=TTT A(2)=UU
      *> Derived: the three prime keys are distinct, so every WRITE succeeds ("00"); r2's alternate key QQ equals r1's
      *> and is allowed by WITH DUPLICATES, which completes with the duplicate-key status "02" (§2002:9.1.12
      *> I-O status 02). A sequential READ NEXT returns the records in prime-key order MMM, TTT, ZZZ: r2, r3, r1, so
      *> K(1)
      *> reads BBB, CCC, AAA (and the second record description R2, which shares the record area, reads r2's ten
      *> bytes "BBBQQMMMSS" after the first); the fourth READ NEXT is at end, "10". START KEY IS GREATER THAN K(2) with K(2) = "MMM"
      *> positions on TTT, so the next READ NEXT returns r3 (K(1) = CCC). READ KEY IS A(1) with A(1) = "PP" returns r3.
      *> READ KEY IS K(2) with K(2) = "ZZZ" returns r1 (K(1) = AAA) and with "QQQ" no record: status "23". The legs
      *> fail separately: a compiler that read K(2) as K(1) would order the records AAA, BBB, CCC and key the READ on
      *> the wrong bytes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5602C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5602-indexed-keys-subscripted-2002.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K(2)
               ALTERNATE RECORD KEY IS A(1) WITH DUPLICATES
               FILE STATUS IS FS(1).
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
          05 T OCCURS 2.
             10 K PIC X(3).
             10 A PIC X(2).
       01 R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01 FST.
          05 FS PIC XX OCCURS 2.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "AAA" TO K(1)
           MOVE "QQ" TO A(1)
           MOVE "ZZZ" TO K(2)
           MOVE "RR" TO A(2)
           WRITE R1
           DISPLAY "W FS=" FS(1)
           MOVE "BBB" TO K(1)
           MOVE "QQ" TO A(1)
           MOVE "MMM" TO K(2)
           MOVE "SS" TO A(2)
           WRITE R1
           DISPLAY "W FS=" FS(1)
           MOVE "CCC" TO K(1)
           MOVE "PP" TO A(1)
           MOVE "TTT" TO K(2)
           MOVE "UU" TO A(2)
           WRITE R1
           DISPLAY "W FS=" FS(1)
           CLOSE F1
           OPEN INPUT F1
           READ F1 NEXT
           DISPLAY "N K1=" K(1) " FS=" FS(1)
           DISPLAY "R2=" R2
           READ F1 NEXT
           DISPLAY "N K1=" K(1) " FS=" FS(1)
           READ F1 NEXT
           DISPLAY "N K1=" K(1) " FS=" FS(1)
           READ F1 NEXT
           DISPLAY "N FS=" FS(1)
           MOVE "MMM" TO K(2)
           START F1 KEY IS GREATER THAN K(2)
           DISPLAY "S FS=" FS(1)
           READ F1 NEXT
           DISPLAY "N K1=" K(1) " FS=" FS(1)
           MOVE "PP" TO A(1)
           READ F1 KEY IS A(1)
           DISPLAY "KA K1=" K(1) " FS=" FS(1)
           MOVE "ZZZ" TO K(2)
           READ F1 KEY IS K(2)
           DISPLAY "KP K1=" K(1) " FS=" FS(1)
           MOVE "QQQ" TO K(2)
           READ F1 KEY IS K(2)
           DISPLAY "KX FS=" FS(1)
           CLOSE F1
           GOBACK.
END PROGRAM PB5602C.
