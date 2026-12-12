      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XI_4_3_4-6
      *> rules: [1985-GR-XI.4.3.4-6]
      *> accept: [85]
      *>---
      *> §1985:XI.4.3.4 GR6 (THE RETURN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETINTO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO SORTWK.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05  SR-KEY   PIC 9.
           05  SR-DATA  PIC X(3).
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ENT      PIC X(4) OCCURS 3 TIMES.
       01  WS-EOF       PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           MOVE SPACES TO TBL.
           SORT SORT-FILE ON ASCENDING KEY SR-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY ENT (1) ENT (2).
           EXIT PROGRAM.
       IN-PROC SECTION.
       IN-PARA.
           MOVE "2ABC" TO SORT-REC.
           RELEASE SORT-REC.
           MOVE "1XYZ" TO SORT-REC.
           RELEASE SORT-REC.
       OUT-PROC SECTION.
       OUT-PARA.
           PERFORM RET-PARA UNTIL WS-EOF = "Y".
           GO TO OUT-EXIT.
       RET-PARA.
           RETURN SORT-FILE INTO ENT (SR-KEY)
               AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "N"
               DISPLAY SORT-REC " " ENT (SR-KEY).
       OUT-EXIT.
           EXIT.
       END PROGRAM RETINTO.
      *>--- test
      *> id: 1985-SR-XI_4_3_3-1
      *> rules: [1985-SR-XI.4.3.3-1]
      *> portable: unverified
      *>---
      *> §1985:XI.4.3.3 SR1 (THE RETURN STATEMENT). A refusal: the rule
      *> forbids line 25 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6827 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETSR1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT-FILE ASSIGN TO SORTWK1.
       DATA DIVISION.
       FILE SECTION.
       SD  SRT-FILE.
       01  SRT-REC.
           05 SRT-KEY PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(5).
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SRT-FILE ON ASCENDING KEY SRT-KEY
               INPUT PROCEDURE IS IN-PARA
               OUTPUT PROCEDURE IS OUT-PARA.
           STOP RUN.
       IN-PARA.
           MOVE "BBBBB" TO SRT-REC.
           RELEASE SRT-REC.
       OUT-PARA.
           RETURN SRT-FILE INTO SRT-REC
               AT END MOVE "Y" TO WS-EOF.
      *>--- test
      *> id: pb5104-return-of-file-no-sort-names-85
      *> rules: [1985-SR-XI.4.3.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5104. §1985:XI.4.3.3 SR3: "A RETURN statement may only be used within the
      *> range of an output procedure associated with a SORT or MERGE statement for file-name-1."
      *> OUT-PROC returns from SORT-B, a sort file no SORT or MERGE statement names. Expected:
      *> COBOL7081 at 85 at the RETURN SORT-B. Fails if the file of the RETURN is not asked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5104RT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-A ASSIGN TO P5104WA.
           SELECT SORT-B ASSIGN TO P5104WB.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-A.
       01  REC-A.
           05  KEY-A PIC X(3).
       SD  SORT-B.
       01  REC-B.
           05  KEY-B PIC X(3).
       PROCEDURE DIVISION.
       MAIN-CTL SECTION.
       M1.
           SORT SORT-A ON ASCENDING KEY KEY-A
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           STOP RUN.
       IN-PROC SECTION.
       I1.
           MOVE "CCC" TO REC-A.
           RELEASE REC-A.
           MOVE "AAA" TO REC-A.
           RELEASE REC-A.
           MOVE "BBB" TO REC-A.
           RELEASE REC-A.
       OUT-PROC SECTION.
       O1.
           RETURN SORT-B AT END GO TO O9.
           DISPLAY KEY-A.
           GO TO O1.
       O9.
           EXIT.
      *>--- test
      *> id: pb5572-return-in-declarative-no-output-procedure-85
      *> rules: [1985-SR-XI.4.3.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5572. §1985:XI.4.3.3 SR3: "A RETURN statement may only be used within the
      *> range of an output procedure associated with a SORT or MERGE statement for
      *> file-name-1." §1985:XI.4.4.4 GR10 puts in the range "all statements in declarative
      *> procedures that are executed as a result of" the range's statements, but the one SORT
      *> of SORT-A has an input procedure and GIVING, no output procedure, so the range is empty
      *> and the RETURN in the declaratives is outside every range. Expected: COBOL7081 at 85 at
      *> the RETURN SORT-A. Fails if a declarative statement is not asked, or an input procedure
      *> is taken for an output one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5572TD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-A ASSIGN TO P5572SB.
           SELECT IN-F ASSIGN TO P5572MT.
           SELECT OUT-F ASSIGN TO P5572OT.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-A.
       01  REC-A.
           05  KEY-A PIC X(3).
       FD  IN-F.
       01  IN-R PIC X(3).
       FD  OUT-F.
       01  OUT-R PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IN-F.
       D2.
           RETURN SORT-A AT END DISPLAY "AT END".
       END DECLARATIVES.
       M SECTION.
       M1.
           SORT SORT-A ON ASCENDING KEY KEY-A
               INPUT PROCEDURE IS IN-PROC
               GIVING OUT-F.
           STOP RUN.
       IN-PROC SECTION.
       I1.
           OPEN INPUT IN-F.
           MOVE "AAA" TO REC-A.
           RELEASE REC-A.
      *>--- test
      *> id: pb5768-return-in-declarative-not-executable-from-range-85
      *> rules: [1985-SR-XI.4.3.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5768. The range of the SORT procedures includes "all
      *> statements in declarative procedures that are executed as a result
      *> of the execution of statements in the range" (§1985:XI.4.4.4 GR7;
      *> GR10 for an output procedure). The USE procedure D applies to F,
      *> and no statement of either procedure is an input-output statement
      *> on F or a CALL, so no statement of the range can execute D: its
      *> RETURN is outside every range and is refused (COBOL7081), as
      *> where no procedure exists at all (kb/Work PB5572). Only the OPEN
      *> of F after the SORT can execute D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5768RET.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SA ASSIGN TO "SA".
           SELECT F ASSIGN TO "nofile.dat" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       SD  SA.
       01  RA.
           05 KA PIC X(3).
       FD  F.
       01  FR PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1. RETURN SA AT END DISPLAY "T13 DECL END".
       END DECLARATIVES.
       M SECTION.
       M1. SORT SA ON ASCENDING KEY KA INPUT PROCEDURE IN-P
           OUTPUT PROCEDURE OUT-P.
           OPEN INPUT F. DISPLAY "T13 FS " FS.
           STOP RUN.
       IN-P SECTION.
       I1. MOVE "ZZZ" TO RA. RELEASE RA.
       OUT-P SECTION.
       O1. RETURN SA AT END GO TO O9.
           DISPLAY "T13 " RA. GO TO O1.
       O9. EXIT.
      *>--- test
      *> id: pb6008-return-in-unreached-section-after-85
      *> rules: [1985-SR-XI.4.3.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB6008 - "A RETURN statement may only be used within
      *> the range of an output procedure associated with a SORT or
      *> MERGE statement for file-name-1" (§1985:XI.4.3.3 SR3). The
      *> output procedure O20 loops by GO TO and leaves by GO TO O20-X,
      *> its last paragraph, where "the return mechanism provides for
      *> termination of the merge" (§1985:XI.4.1.4 GR9). No path of its
      *> range reaches section O99, written after it, so the RETURN
      *> there is outside every range. Refused COBOL7081, as the same
      *> section written before O20 is; it was accepted while a GO TO's
      *> destination was taken to flow on to the end of the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6008RA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "P6008IN1".
           SELECT IN2 ASSIGN TO "P6008IN2".
           SELECT SD-FILE ASSIGN TO "P6008WRK".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(4).
       FD  IN2.
       01  IN2-REC PIC X(4).
       SD  SD-FILE.
       01  SD-REC.
           05 SD-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           MERGE SD-FILE ON ASCENDING KEY SD-KEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS O20.
           DISPLAY "DONE".
           STOP RUN.
       O20 SECTION.
       O20-1.
           RETURN SD-FILE AT END GO TO O20-X.
           DISPLAY "O20 " SD-KEY.
           GO TO O20-1.
       O20-X.
           EXIT.
       O99 SECTION.
       O99-1.
           RETURN SD-FILE AT END GO TO O99-X.
           DISPLAY "O99 " SD-KEY.
       O99-X.
           EXIT.
      *>--- test
      *> id: pb6008_return_through_fall_through_85
      *> rules: [1985-SR-XI.4.3.3-3]
      *> accept: [85]
      *>---
      *> kb/Work PB6008 - the accepting control of
      *> pb6008-return-in-unreached-section-after-85. The range of an
      *> output procedure "includes all statements that are executed
      *> as the result of a transfer of control by CALL, EXIT, GO TO,
      *> and PERFORM statements in the range of the output procedure"
      *> (§1985:XI.4.4.4 GR10). O1 goes to H1, written after OUT-PROC;
      *> H1 falls through to H2, whose RETURN is therefore in the
      *> range, and H2 leaves by GO TO O9, the procedure's last
      *> paragraph. Expected output: H1, AAA, BBB.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6008FT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-A ASSIGN TO P6008FT.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-A.
       01  REC-A.
           05  KEY-A PIC X(3).
       PROCEDURE DIVISION.
       MAIN-CTL SECTION.
       M1.
           SORT SORT-A ON ASCENDING KEY KEY-A
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           EXIT PROGRAM.
       IN-PROC SECTION.
       I1.
           MOVE "BBB" TO REC-A.
           RELEASE REC-A.
           MOVE "AAA" TO REC-A.
           RELEASE REC-A.
       OUT-PROC SECTION.
       O1.
           GO TO H1.
       O9.
           EXIT.
       HELPERS SECTION.
       H1.
           DISPLAY "H1".
       H2.
           RETURN SORT-A AT END GO TO O9.
           DISPLAY KEY-A.
           GO TO H2.
       END PROGRAM PB6008FT.
