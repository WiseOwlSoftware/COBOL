      *>--- conformance-case
      *> id: pb7510-start-key-other-relative-subscript
      *> rules: [2002-SR-14.8.37.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7510 - the RELATIVE KEY is RK (I), so START KEY IS
      *> GREATER THAN RK (J) names another data item, though I and J may
      *> hold the same value: §2002:14.8.37.2 SR5, "For relative files,
      *> data-name-1, if specified, shall be the data item specified in
      *> the RELATIVE KEY clause in the associated file control entry."
      *> A syntax rule is judged on the program as written, and RK (J)
      *> is not the item the clause specifies.
      *> cite.py: OK  §2002:14.8.37.2 SR5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7510SR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb7510-start-key-other.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK (I).
       DATA DIVISION.
       FILE SECTION.
       FD  RLF.
       01  RL-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  RK-TAB.
           05  RK PIC 99 OCCURS 3 TIMES.
       01  I  PIC 9 VALUE 1.
       01  J  PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           OPEN INPUT RLF
           START RLF KEY IS GREATER THAN RK (J)
           CLOSE RLF
           STOP RUN.
