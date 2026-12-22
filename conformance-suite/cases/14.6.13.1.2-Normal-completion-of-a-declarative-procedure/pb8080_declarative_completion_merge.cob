*>--- conformance-case
*> id: pb8080_declarative_completion_merge
*> rules: [GR-14.6.13.1.2-1, GR-14.9.24.4-12, 2014-GR-14.6.12.1.1-1,
*>    2014-GR-14.9.23.3-12, 2002-GR-14.5.12.1.1-1, 2002-GR-14.8.23.3-12]
*> accept: {from: 2002}
*> requires: [A.4.11, A.4.12]
*> source-format: free
*> portable: unverified
*>---
      *> When a declarative completes normally, by edition, seen in the
      *> MERGE whose implicit OPEN ran it: when that OPEN fails "and there
      *> is an applicable USE procedure that completes normally, processing
      *> for the file connector that caused the exception condition is
      *> bypassed", otherwise the MERGE statement is terminated
      *> (§2002:14.8.23.3 GR12a, §2014:14.9.23.3 GR12a, §2023:14.9.24.4
      *> GR12a).
      *>
      *> A declarative completes normally when none of a list of statements
      *> "that is specified in this function, method, or program is
      *> executed" during it, RESUME among them (§2002:14.5.12.1.1 GR1,
      *> §2014:14.6.12.1.1 GR1, §2023:14.6.13.1.2 GR1), and, at COBOL-2023
      *> only, no "fatal exception occurs within the scope of the
      *> declarative".
      *>
      *> Every BAD-n file is in a directory that does not exist, so its
      *> implicit OPEN OUTPUT fails with I-O status 30, fatal, and the
      *> declarative of the file runs to its end. OUT-G, the next file,
      *> holds OLD before each leg: a MERGE that goes on writes A and B to
      *> it, a terminated one leaves OLD.
      *>   L1: the declarative does nothing else: normal at every edition.
      *>   L2: its ON SIZE ERROR phrase takes a fatal size error: normal at
      *>       COBOL-2002 and COBOL-2014, not at COBOL-2023.
      *>   L3: it CALLs a program whose own declarative ends a fatal
      *>       EC-SIZE-ZERO-DIVIDE with a RESUME. That RESUME is not
      *>       specified in this program, so the leg is as L2.
      *>   L4: it raises the nonfatal EC-USER-NEST, whose declarative, of
      *>       this same program, ends with a RESUME. A RESUME specified in
      *>       this program was executed within its scope: it does not
      *>       complete normally at any edition, although it ran to its end.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8080M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRC-A ASSIGN TO "PB8080A.DAT" FILE STATUS IS ST-A.
           SELECT SRC-B ASSIGN TO "PB8080B.DAT" FILE STATUS IS ST-B.
           SELECT OUT-G ASSIGN TO "PB8080G.DAT" FILE STATUS IS ST-G.
           SELECT BAD-1 ASSIGN TO "PB8080-NO-DIR/1.DAT" FILE STATUS IS ST-1.
           SELECT BAD-2 ASSIGN TO "PB8080-NO-DIR/2.DAT" FILE STATUS IS ST-2.
           SELECT BAD-3 ASSIGN TO "PB8080-NO-DIR/3.DAT" FILE STATUS IS ST-3.
           SELECT BAD-4 ASSIGN TO "PB8080-NO-DIR/4.DAT" FILE STATUS IS ST-4.
           SELECT S ASSIGN TO "PB8080M.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD SRC-A.
       01 REC-A PIC X(3).
       FD SRC-B.
       01 REC-B PIC X(3).
       FD OUT-G.
       01 REC-G PIC X(3).
       FD BAD-1.
       01 REC-1 PIC X(3).
       FD BAD-2.
       01 REC-2 PIC X(3).
       FD BAD-3.
       01 REC-3 PIC X(3).
       FD BAD-4.
       01 REC-4 PIC X(3).
       SD S.
       01 SR PIC X(3).
       WORKING-STORAGE SECTION.
       01 ST-A PIC XX.
       01 ST-B PIC XX.
       01 ST-G PIC XX.
       01 ST-1 PIC XX.
       01 ST-2 PIC XX.
       01 ST-3 PIC XX.
       01 ST-4 PIC XX.
       01 LEG PIC 9.
       01 N PIC 9 VALUE 9.
       01 E PIC X.
       >>TURN EC-USER-NEST CHECKING ON
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON BAD-1.
       D-1-P.
           DISPLAY "L" LEG " USE " ST-1.
       D-2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON BAD-2.
       D-2-P.
           ADD 1 TO N
               ON SIZE ERROR DISPLAY "L" LEG " SIZE ERROR PHRASE"
           END-ADD.
           DISPLAY "L" LEG " USE " ST-2.
       D-3 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON BAD-3.
       D-3-P.
           CALL "PB8080MSUB".
           DISPLAY "L" LEG " USE " ST-3.
       D-4 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON BAD-4.
       D-4-P.
           RAISE EXCEPTION EC-USER-NEST.
           DISPLAY "L" LEG " USE " ST-4.
       D-NEST SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-NEST.
       D-NEST-P.
           DISPLAY "L" LEG " RESUME".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M-1.
           OPEN OUTPUT SRC-A.
           MOVE "A" TO REC-A.
           WRITE REC-A.
           CLOSE SRC-A.
           OPEN OUTPUT SRC-B.
           MOVE "B" TO REC-B.
           WRITE REC-B.
           CLOSE SRC-B.
           MOVE 1 TO LEG.
           PERFORM SEED-OUT.
           MERGE S ON ASCENDING KEY SR USING SRC-A SRC-B GIVING BAD-1 OUT-G.
           PERFORM SHOW-OUT.
           MOVE 2 TO LEG.
           PERFORM SEED-OUT.
           MERGE S ON ASCENDING KEY SR USING SRC-A SRC-B GIVING BAD-2 OUT-G.
           PERFORM SHOW-OUT.
           MOVE 3 TO LEG.
           PERFORM SEED-OUT.
           MERGE S ON ASCENDING KEY SR USING SRC-A SRC-B GIVING BAD-3 OUT-G.
           PERFORM SHOW-OUT.
           MOVE 4 TO LEG.
           PERFORM SEED-OUT.
           MERGE S ON ASCENDING KEY SR USING SRC-A SRC-B GIVING BAD-4 OUT-G.
           PERFORM SHOW-OUT.
           STOP RUN.
       SEED-OUT.
           OPEN OUTPUT OUT-G.
           MOVE "OLD" TO REC-G.
           WRITE REC-G.
           CLOSE OUT-G.
       SHOW-OUT.
           MOVE "N" TO E.
           OPEN INPUT OUT-G.
           PERFORM UNTIL E = "Y"
               READ OUT-G
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY "L" LEG " OUT " REC-G
               END-READ
           END-PERFORM.
           CLOSE OUT-G.
       END PROGRAM PB8080M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8080MSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 0.
       01 Q PIC 9 VALUE 5.
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-ZERO SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       D-ZERO-1.
           DISPLAY "SUB RESUME".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M-1.
           DIVIDE Z INTO Q.
           DISPLAY "SUB ENDS".
           GOBACK.
       END PROGRAM PB8080MSUB.
