      *>--- conformance-case
      *> id: l1c15_initial_container_resets_nested
      *> rules: [GR-14.6.2.3.2-1, GR-14.6.2.3.2-2, 1985-GR-X.2.4.2-4, 1985-GR-X.3.1.4-3,
      *>    2014-GR-11.10.3-3, 2014-GR-14.6.2.1.2.1-2,
      *>    2014-GR-14.6.2.1.2.1-L2.2, 1985-GR-X.5.2.4-6, 2002-GR-11.9.3-3,
      *>    GR-11.10.4-3, 2002-GR-14.5.2.1.2.1-L2.2,
      *>    GR-14.6.2.3.2-L2.3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> ISO §2023:14.6.2.3.2 initial state case 2 — CALLing an INITIAL
      *> program resets the static data of the programs it directly AND
      *> indirectly contains.
      *> Rule: "Static data is placed in the initial state: ... 2) The
      *> first time the program in which it is described is activated
      *> after the execution of an activating statement referencing a
      *> program that possesses the initial attribute and directly or
      *> indirectly contains the program."
      *> cite.py: OK  §2023:14.6.2.3.2 2)  (Initial state)
      *> Initial state includes "3) The function, method, or program's
      *> internal file connectors are initialized by setting them to
      *> not be in any open mode." (same clause, second list).
      *> §2023:14.6.2.3.3: "Static data is in the last-used state except
      *> when it is in the initial state as defined above."
      *> cite.py: OK  §2023:14.6.2.3.3   (Last-used state)
      *> Structure: L1C15D (INITIAL) contains L1C15E (M PIC 99 VALUE 0,
      *> internal file FE) which contains L1C15F (I PIC 99 VALUE 0).
      *> Neither E nor F is INITIAL or RECURSIVE, so their WS is static.
      *> L1C15G is a separate non-initial, non-contained control.
      *> DERIVATION:
      *>  Pass 1 (first activation in the run unit, case 1): E adds 1
      *>   to M -> "E M= 1"; E opens FE OUTPUT, never closes it ->
      *>   "E FS=00"; F adds 1 to I -> "F I= 1".
      *>  Pass 2: CALL "L1C15D" references an INITIAL program that
      *>   directly contains E and indirectly contains F, so case 2
      *>   puts both in initial state again: M=0 -> "E M= 1", FE in no
      *>   open mode so OPEN OUTPUT succeeds -> "E FS=00" (last-used
      *>   would leave FE open: status 41), I=0 -> "F I= 1" (last-used
      *>   would print 2).
      *>  E has a second internal file, FE2, opened and never closed
      *>   too: "E FS2=00" in both passes. A compiler that takes one of
      *>   the file connectors only out of its open mode gives 41 in
      *>   pass 2 for the other.
      *>  Control G: not contained in any initial program, so its K is
      *>   in last-used state on the second CALL -> "G K= 1", "G K= 2".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C15C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "PASS 1".
           CALL "L1C15D".
           DISPLAY "PASS 2".
           CALL "L1C15D".
           CALL "L1C15G".
           CALL "L1C15G".
           STOP RUN.
       END PROGRAM L1C15C.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C15D IS INITIAL PROGRAM.
       PROCEDURE DIVISION.
       D-P.
           CALL "L1C15E".
           EXIT PROGRAM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C15E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FE ASSIGN TO "L1C15E.DAT"
               FILE STATUS IS FS.
           SELECT FE2 ASSIGN TO "L1C15E2.DAT"
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD FE.
       01 RE PIC X(4).
       FD FE2.
       01 RE2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 M  PIC 99 VALUE 0.
       01 FS PIC XX.
       01 FS2 PIC XX.
       01  M-E PIC Z9.
       PROCEDURE DIVISION.
       E-P.
           ADD 1 TO M.
           MOVE M TO M-E
           DISPLAY "E M=" M-E.
           OPEN OUTPUT FE.
           DISPLAY "E FS=" FS.
           OPEN OUTPUT FE2.
           DISPLAY "E FS2=" FS2.
           CALL "L1C15F".
           EXIT PROGRAM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C15F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 99 VALUE 0.
       01  I-E PIC Z9.
       PROCEDURE DIVISION.
       F-P.
           ADD 1 TO I.
           MOVE I TO I-E
           DISPLAY "F I=" I-E.
           EXIT PROGRAM.
       END PROGRAM L1C15F.
       END PROGRAM L1C15E.
       END PROGRAM L1C15D.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C15G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 99 VALUE 0.
       01  K-E PIC Z9.
       PROCEDURE DIVISION.
       G-P.
           ADD 1 TO K.
           MOVE K TO K-E
           DISPLAY "G K=" K-E.
           EXIT PROGRAM.
       END PROGRAM L1C15G.
