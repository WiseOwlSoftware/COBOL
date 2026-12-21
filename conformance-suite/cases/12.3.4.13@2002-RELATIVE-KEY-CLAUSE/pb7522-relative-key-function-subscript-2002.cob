      *>--- conformance-case
      *> id: pb7522-relative-key-function-subscript-2002
      *> rules: [2002-FMT-12.3.4.13.1, 2002-SR-12.3.4.13.2-1, 2002-GR-12.3.4.13.3-2,
      *>    2002-FMT-12.3.4.7.1, 2002-GR-12.3.4.7.3-1, 2002-GR-14.8.29.3-22,
      *>    2002-SR-14.8.37.2-5, 2002-GR-8.4.1.2.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7522 - the clause's subscript is written as a
      *> function-identifier, FUNCTION MOD (V, 10), where the source
      *> test writes V. A subscript is an arithmetic expression
      *> (§2002:8.4.1.2.1), and an arithmetic expression may be an
      *> identifier referencing a numeric data item (§2002:8.8.1 p1),
      *> which a numeric function-identifier is. The subscript is
      *> evaluated where the clause identifies its operand, each time,
      *> as the data-name V was: V holds one digit, so MOD (V, 10) is V
      *> and every line below is the source test's.
      *> The source test's index-name RX is an index-name, which is
      *> no operand of an arithmetic expression (§2002:8.8.1 p1), so
      *> the data item RN holds each value RX held and V is RN.
      *> cite.py: OK  §2002:8.4.1.2.1, §2002:8.8.1 p1
      *>
      *> kb/Work PB7510 - at COBOL-2002 the RELATIVE KEY operand may be
      *> subscripted by an index-name and the FILE STATUS operand by a
      *> data-name, and each input-output statement reads and sets the
      *> element the subscript names when the statement executes.
      *> §2002:12.3.4.13.2 SR1 says only "Data-name-1 may be qualified."
      *> and a data-name-n includes "subscription if needed" (§2002:5.1.3).
      *> §2002:12.3.4.13.3 GR2: "The relative key data item associated
      *> with the execution of an input-output statement is the data
      *> item referenced by data-name-1", identified when the statement
      *> evaluates it (§2002:14.5.4 p2). §2002:14.8.29.3 GR22: "the
      *> execution of a READ statement moves the relative record number
      *> of the record made available to the relative key data item".
      *> §2002:14.8.37.2 SR5: "For relative files, data-name-1, if
      *> specified, shall be the data item specified in the RELATIVE KEY
      *> clause", here RK (RX) written as the clause writes it.
      *> cite.py: OK  §2002:12.3.4.13.3 GR2, §2002:14.8.29.3 GR22,
      *>    §2002:14.8.37.2 SR5, §2002:14.5.4 p2
      *>
      *> Derived. FS-TAB starts as dashes, RK-TAB as zeros. With RX = 1
      *> and RK (1) = 4 the first WRITE (dynamic access) writes AAA at
      *> slot 4; with RX = 2 and RK (2) = 6 the second writes BBB at
      *> slot 6; OPEN, both WRITEs and CLOSE store "00" in FS (1) (J = 1):
      *> W 00---- 040600. OPEN INPUT; READ NEXT with RX = 3 makes record 4
      *> available and moves 4 to RK (3): N 040604 AAA. READ NEXT with
      *> RX = 1 makes record 6 available and moves 6 to RK (1):
      *> N 060604 BBB. READ NEXT with RX = 2 and J = 2 finds no next
      *> record: AT END displays END, "10" (§2002:9.1.12.3 GR1a) goes to
      *> FS (2) and no key moves: E 0010-- 060604. A random READ with
      *> RX = 3, RK (3) = 4 and J = 3 reads slot 4, "00" in FS (3):
      *> R 001000 AAA. A random READ with RX = 1, RK (1) = 5 and J = 1
      *> finds no record at slot 5: INVALID KEY displays INVALID, "23"
      *> (§2002:9.1.12.4 GR3a) in FS (1): X 231000. START KEY IS GREATER
      *> THAN RK (RX) with RX = 2 and RK (2) = 3 positions at record 4,
      *> and READ NEXT makes it available, moving 4 to RK (2), both "00"
      *> in FS (1): S 001000 050404 AAA. A key read from, or a status or
      *> a record number stored into, another element shows in a line.
      *> cite.py: OK  §2002:9.1.12.3 GR1a, §2002:9.1.12.4 GR3a
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7510RK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb7510-relative-key-varying.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK (FUNCTION MOD (RN, 10))
               FILE STATUS IS FS (J).
       DATA DIVISION.
       FILE SECTION.
       FD  RLF.
       01  RL-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  RK-TAB.
           05  RK PIC 99 OCCURS 3 TIMES INDEXED BY RX.
       01  FS-TAB.
           05  FS PIC XX OCCURS 3 TIMES.
       01  J  PIC 9 VALUE 1.
       01  RN PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           MOVE ALL "-" TO FS-TAB
           MOVE ZERO TO RK-TAB
           MOVE 1 TO RN
           OPEN OUTPUT RLF
           MOVE 4 TO RK (1)
           MOVE "AAA" TO RL-REC
           WRITE RL-REC INVALID KEY DISPLAY "BAD" END-WRITE
           MOVE 2 TO RN
           MOVE 6 TO RK (2)
           MOVE "BBB" TO RL-REC
           WRITE RL-REC INVALID KEY DISPLAY "BAD" END-WRITE
           CLOSE RLF
           DISPLAY "W " FS-TAB " " RK-TAB
           OPEN INPUT RLF
           MOVE 3 TO RN
           READ RLF NEXT AT END DISPLAY "END" END-READ
           DISPLAY "N " RK-TAB " " RL-REC
           MOVE 1 TO RN
           READ RLF NEXT AT END DISPLAY "END" END-READ
           DISPLAY "N " RK-TAB " " RL-REC
           MOVE 2 TO RN
           MOVE 2 TO J
           READ RLF NEXT AT END DISPLAY "END" END-READ
           DISPLAY "E " FS-TAB " " RK-TAB
           MOVE 4 TO RK (3)
           MOVE 3 TO RN
           MOVE 3 TO J
           READ RLF INVALID KEY DISPLAY "BAD" END-READ
           DISPLAY "R " FS-TAB " " RL-REC
           MOVE 5 TO RK (1)
           MOVE 1 TO RN
           MOVE 1 TO J
           READ RLF INVALID KEY DISPLAY "INVALID" END-READ
           DISPLAY "X " FS-TAB
           MOVE 3 TO RK (2)
           MOVE 2 TO RN
           START RLF KEY IS GREATER THAN RK (FUNCTION MOD (RN, 10))
               INVALID KEY DISPLAY "BAD"
           END-START
           READ RLF NEXT AT END DISPLAY "END" END-READ
           DISPLAY "S " FS-TAB " " RK-TAB " " RL-REC
           CLOSE RLF
           STOP RUN.
