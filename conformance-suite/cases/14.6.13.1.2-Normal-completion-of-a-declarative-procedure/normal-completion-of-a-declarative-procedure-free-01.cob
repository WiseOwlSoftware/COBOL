*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1122_declarative_fatal_in_scope_merge
*> rules: [GR-14.6.13.1.2-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1122 - §2023:14.6.13.1.2 GR1: a declarative does not complete
      *> normally when "a fatal exception occurs within the scope of the
      *> declarative", and the MERGE whose implicit OPEN selected it is
      *> terminated (§2023:14.9.24.4 GR12a).
      *>
      *> THE RULES.
      *> §2023:14.6.13.1.2 GR1: "An EXIT PROGRAM, GOBACK, RESUME, or STOP
      *>   statement that is specified in this function, method, or
      *>   program is executed, or a fatal exception occurs within the
      *>   scope of the declarative."
      *>   OK  §2023:14.6.13.1.2 GR1  (Normal completion of a declarative procedure)
      *> §2023:14.9.24.4 GR12a: "If a fatal exception condition exists as a
      *>   result of this implicit OPEN statement and there is an
      *>   applicable USE procedure that completes normally, processing
      *>   for the file connector that caused the exception condition is
      *>   bypassed", and otherwise the MERGE statement is terminated.
      *>   OK  §2023:14.9.24.4 GR12  (General rules)
      *> §2023:14.9.33.4 GR2a 2: RESUME AT NEXT STATEMENT in D-SUB returns
      *>   control to the implicit CONTINUE after the statement of
      *>   D-BADF that raised the condition.
      *>   OK  §2023:14.9.33.4 GR2  (General rules)
      *>
      *> DERIVATION. Every BAD-x file lives in a directory that does not
      *> exist, so the MERGE's implicit OPEN OUTPUT of it fails (status
      *> 30, fatal) and selects the Format 1 declarative naming it. The
      *> file after it, OUT-G, holds OLD before each leg, so whether the
      *> MERGE went on shows in OUT-G.
      *>   L1 (control): D-BADC falls off its end having raised nothing,
      *>      so it completes normally; BAD-C is bypassed and the MERGE
      *>      writes OUT-G: A B C D. Without this leg, a MERGE that
      *>      always stopped would pass the legs below.
      *>   L2: D-BADR executes RESUME AT NEXT STATEMENT, a RESUME was
      *>      executed, so it does not complete normally: the MERGE is
      *>      terminated and OUT-G still holds OLD.
      *>   L3: D-BADF falls off its end too, but on the way its checked
      *>      subscript WS-T (WS-N), WS-N = 9 over OCCURS 3, raises the
      *>      FATAL EC-BOUND-SUBSCRIPT within its scope (Table 13), which
      *>      D-SUB handles with RESUME AT NEXT STATEMENT. A fatal
      *>      exception occurred within D-BADF's scope, so it does NOT
      *>      complete normally and the MERGE is terminated exactly as in
      *>      L2: OUT-G still holds OLD.
      *>   L4: the declarative D-BADG is a GLOBAL one that PERFORMs the
      *>      local declarative D-RES (§2023:14.9.49.3 SR4 allows a PERFORM
      *>      of another declarative section's procedure), whose RESUME
      *>      is executed within D-BADG's scope of execution and so is
      *>      a CONTINUE (§2023:14.9.33.4 GR1: the statement after it, L4-USE-
      *>      RES-AFTER, runs). A RESUME was nevertheless EXECUTED, so
      *>      D-BADG does not complete normally (§2023:14.6.13.1.2 GR1) and the
      *>      MERGE is terminated: OUT-G still holds OLD.
      *>   OK  §2023:14.9.33.4 GR1  (General rules)
      *>   OK  §2023:14.9.49.3 SR4  (Syntax rules)
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1122MRG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRC-A ASSIGN TO "pb1122a.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS SA-ST.
           SELECT SRC-B ASSIGN TO "pb1122b.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS SB-ST.
           SELECT OUT-G ASSIGN TO "pb1122g.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS OG-ST.
           SELECT BAD-C ASSIGN TO "pb1122-no-such-dir/c.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS BC-ST.
           SELECT BAD-R ASSIGN TO "pb1122-no-such-dir/r.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS BR-ST.
           SELECT BAD-F ASSIGN TO "pb1122-no-such-dir/f.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS BF-ST.
           SELECT BAD-G ASSIGN TO "pb1122-no-such-dir/g.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS BG-ST.
           SELECT SRT-FILE ASSIGN TO "pb1122w.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD SRC-A.
       01 SA-REC   PIC X(3).
       FD SRC-B.
       01 SB-REC   PIC X(3).
       FD OUT-G.
       01 OG-REC   PIC X(3).
       FD BAD-C.
       01 BC-REC   PIC X(3).
       FD BAD-R.
       01 BR-REC   PIC X(3).
       FD BAD-F.
       01 BF-REC   PIC X(3).
       FD BAD-G.
       01 BG-REC   PIC X(3).
       SD SRT-FILE.
       01 SRT-REC  PIC X(3).
       WORKING-STORAGE SECTION.
       01 SA-ST    PIC XX.
       01 SB-ST    PIC XX.
       01 OG-ST    PIC XX.
       01 BC-ST    PIC XX.
       01 BR-ST    PIC XX.
       01 BF-ST    PIC XX.
       01 BG-ST    PIC XX.
       01 LEG      PIC XX.
       01 EOF-FLAG PIC X.
       01 WS-N     PIC 9 VALUE 9.
       01 WS-TBL.
           05 WS-T PIC X OCCURS 3 TIMES VALUE "Q".
       01 WS-X     PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-BADC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON BAD-C.
       D-BADC-P.
           DISPLAY LEG "-USE-BADC=" BC-ST.
       D-BADR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON BAD-R.
       D-BADR-P.
           DISPLAY LEG "-USE-BADR=" BR-ST.
           RESUME AT NEXT STATEMENT.
       D-BADF SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON BAD-F.
       D-BADF-P.
           DISPLAY LEG "-USE-BADF-START".
           MOVE WS-T (WS-N) TO WS-X.
           DISPLAY LEG "-USE-BADF-END".
       D-BADG SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON BAD-G.
       D-BADG-P.
           DISPLAY LEG "-USE-BADG-START".
           PERFORM D-RES-P.
           DISPLAY LEG "-USE-BADG-END".
       D-RES SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       D-RES-P.
           DISPLAY LEG "-USE-RES".
           RESUME AT NEXT STATEMENT.
           DISPLAY LEG "-USE-RES-AFTER".
       D-SUB SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D-SUB-P.
           DISPLAY LEG "-USE-SUB".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       SEED.
           OPEN OUTPUT SRC-A.
           MOVE "A" TO SA-REC WRITE SA-REC.
           MOVE "C" TO SA-REC WRITE SA-REC.
           CLOSE SRC-A.
           OPEN OUTPUT SRC-B.
           MOVE "B" TO SB-REC WRITE SB-REC.
           MOVE "D" TO SB-REC WRITE SB-REC.
           CLOSE SRC-B.
       LEG-1.
           MOVE "L1" TO LEG.
           PERFORM SEED-OUT.
           MERGE SRT-FILE ON ASCENDING KEY SRT-REC
               USING SRC-A SRC-B GIVING BAD-C OUT-G.
           DISPLAY "L1-AFTER=" BC-ST.
           PERFORM SHOW-OUT.
       LEG-2.
           MOVE "L2" TO LEG.
           PERFORM SEED-OUT.
           MERGE SRT-FILE ON ASCENDING KEY SRT-REC
               USING SRC-A SRC-B GIVING BAD-R OUT-G.
           DISPLAY "L2-AFTER=" BR-ST.
           PERFORM SHOW-OUT.
       LEG-3.
           MOVE "L3" TO LEG.
           PERFORM SEED-OUT.
           MERGE SRT-FILE ON ASCENDING KEY SRT-REC
               USING SRC-A SRC-B GIVING BAD-F OUT-G.
           DISPLAY "L3-AFTER=" BF-ST.
           PERFORM SHOW-OUT.
       LEG-4.
           MOVE "L4" TO LEG.
           PERFORM SEED-OUT.
           MERGE SRT-FILE ON ASCENDING KEY SRT-REC
               USING SRC-A SRC-B GIVING BAD-G OUT-G.
           DISPLAY "L4-AFTER=" BG-ST.
           PERFORM SHOW-OUT.
           GOBACK.
       UTIL-SECT SECTION.
       SEED-OUT.
           OPEN OUTPUT OUT-G.
           MOVE "OLD" TO OG-REC WRITE OG-REC.
           CLOSE OUT-G.
       SHOW-OUT.
           MOVE "N" TO EOF-FLAG.
           OPEN INPUT OUT-G.
           PERFORM UNTIL EOF-FLAG = "Y" OR OG-ST NOT = "00"
               READ OUT-G
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY LEG "-OUT=" OG-REC
               END-READ
           END-PERFORM.
           CLOSE OUT-G.
END PROGRAM PB1122MRG.
*>--- test
*> id: pb367b_sort_use_not_normal
*> rules: [GR-14.6.13.1.2-1, GR-14.9.40.4-12, GR-14.9.40.4-17, GR-14.9.49.4-7, GR-14.9.49.4-12]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB367b - 14.9.40.4 GR17: "If a USE procedure invoked while a format 1 SORT statement is
      *> active does not complete normally, the SORT statement is terminated."
      *>
      *> THE SETUP. S-IN is never created, so the SORT's implicit initiation of the USING file -
      *> 14.9.40.4 GR12 a), "The initiation is performed as if an OPEN statement with the INPUT phrase ...
      *> had been executed" - is unsuccessful (9.1.13.4: I-O status 35, an OPEN of a non-optional file that
      *> is not available). 14.9.40.4 GR12's own closing paragraph - "These implicit functions are performed
      *> such that any applicable USE procedures are executed" - selects D-IN by GR3 a) (a format 1 USE
      *> naming file-name-1) and GR6 a).
      *>
      *> WHAT THE RULES THEN REQUIRE, LINE BY LINE:
      *>  . D-IN displays DECL-RAN and executes RESUME AT NEXT STATEMENT. 14.6.13.1.2 #1 - a declarative
      *>    procedure completes normally only if no "EXIT PROGRAM, GOBACK, RESUME, or STOP statement ... is
      *>    executed" - so this procedure does NOT complete normally.
      *>  . GR17 therefore terminates the SORT statement. The OUTPUT PROCEDURE is part of the SORT's own
      *>    execution (GR14: "control passes to it after the file referenced by file-name-1 has been
      *>    sequenced by the SORT statement"), so a terminated SORT never passes control to it and
      *>    OUT-P-RAN is NOT displayed.
      *>  . 14.9.33.4 GR2 a) 1. puts the resume landing at the same place from the other direction: the
      *>    implicit OPEN is not a statement of the program, so "the applicable statement is the one in
      *>    which the exception condition was raised" is the SORT, and control goes to the implicit CONTINUE
      *>    after it => AFTER-SORT.
      *>  . The run then proves the sort file is usable again - a second SORT with an INPUT PROCEDURE
      *>    releasing one record runs to completion => SORTED=A. A terminated SORT statement is not a
      *>    terminated run unit (14.6.12 is nowhere in GR17), and the sort store is released either way.
      *>
      *> EXPECTED (computed from the rules above, not from a run):
      *>    DECL-RAN / AFTER-SORT / SORTED=A / DONE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB367BSRTUSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S-IN ASSIGN TO "pb367b-sort-absent.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS-IN.
           SELECT SW-FILE ASSIGN TO "pb367b-sortwork.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  S-IN.
       01  S-IN-REC PIC X.
       SD  SW-FILE.
       01  SW-REC.
           05  SW-KEY PIC X.
       WORKING-STORAGE SECTION.
       01  FS-IN PIC XX VALUE "00".
       01  W-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IN SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON S-IN.
       D-IN-P.
           DISPLAY "DECL-RAN".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SORT SW-FILE ON ASCENDING KEY SW-KEY
               USING S-IN
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "AFTER-SORT".
           SORT SW-FILE ON ASCENDING KEY SW-KEY
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT2-P.
           DISPLAY "DONE".
           GOBACK.
       IN-SECT SECTION.
       IN-P.
           MOVE "A" TO SW-REC.
           RELEASE SW-REC.
       OUT-SECT SECTION.
       OUT-P.
           DISPLAY "OUT-P-RAN".
       OUT2-SECT SECTION.
       OUT2-P.
           RETURN SW-FILE AT END MOVE "Y" TO W-EOF END-RETURN.
           IF W-EOF = "N" DISPLAY "SORTED=" SW-KEY END-IF.
END PROGRAM PB367BSRTUSE.
