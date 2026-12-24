      *>--- conformance-case
      *> id: pb7510-relative-key-subscript-bound-2002
      *> rules: [2002-GR-12.3.4.13.3-2, 2002-GR-8.4.1.2.3-2, 2002-GR-14.5.12.1.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7510 - a RELATIVE KEY subscript read at run time is
      *> range-tested like any other subscript when the input-output
      *> statement reads the relative key data item it names.
      *> §2002:12.3.4.13.3 GR2: "The relative key data item associated
      *> with the execution of an input-output statement is the data
      *> item referenced by data-name-1". §2002:8.4.1.2.3 GR2: a
      *> subscript "greater than the highest permissible occurrence
      *> number" sets EC-BOUND-SUBSCRIPT, a fatal exception condition
      *> (§2002:14.5.12.1.5 Table 14); with checking enabled and an
      *> applicable USE statement, "the associated declarative is
      *> executed. If execution of the declarative completes normally
      *> the execution of the run unit is terminated abnormally"
      *> (§2002:14.5.12.1.2 GR2).
      *> cite.py: OK  §2002:12.3.4.13.3 GR2, §2002:8.4.1.2.3 GR2,
      *>    §2002:14.5.12.1.5 Table 14, §2002:14.5.12.1.2 GR2
      *>
      *> Derived. With I = 2 and RK (2) = 3 the WRITE (random access)
      *> writes slot 3 and stores "00" in FS: W 00 030. The file is
      *> closed and opened for input, and the random READ
      *> with I = 4 reads RK (4), and RK has 3 occurrences:
      *> EC-BOUND-SUBSCRIPT exists, the declarative displays BOUND and
      *> the exception-name (§2002:15.28 EXCEPTION-STATUS), and the run
      *> unit ends, so NOT REACHED is never displayed.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7510RB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb7510-relative-key-bound.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK (I)
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RLF.
       01  RL-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  RK-TAB.
           05  RK PIC 9 OCCURS 3 TIMES.
       01  FS PIC XX VALUE "--".
       01  I  PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BOUND-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       BOUND-PARA.
           DISPLAY "BOUND " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           MOVE ZERO TO RK-TAB
           OPEN OUTPUT RLF
           MOVE 3 TO RK (2)
           MOVE "AAA" TO RL-REC
           WRITE RL-REC INVALID KEY DISPLAY "BAD" END-WRITE
           DISPLAY "W " FS " " RK-TAB
           CLOSE RLF
           OPEN INPUT RLF
           MOVE 4 TO I
           READ RLF INVALID KEY DISPLAY "BAD" END-READ
           DISPLAY "NOT REACHED " FS
           STOP RUN.
