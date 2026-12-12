      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XI_4_2_4-3
      *> rules: [1985-GR-XI.4.2.4-3]
      *> accept: [85]
      *>---
      *> §1985:XI.4.2.4 GR3 (THE RELEASE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO SORTWK.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05  SR-KEY  PIC X(3).
           05  SR-REST PIC X(2).
       WORKING-STORAGE SECTION.
       01  WS-SRC PIC X(7).
       PROCEDURE DIVISION.
       MAIN-PARA SECTION.
       M1.
           SORT SORT-FILE ON ASCENDING KEY SR-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           EXIT PROGRAM.
       IN-PROC SECTION.
       I1.
           MOVE "ZZZ99XX" TO WS-SRC.
           RELEASE SORT-REC FROM WS-SRC.
           MOVE "AAA11YY" TO WS-SRC.
           RELEASE SORT-REC FROM WS-SRC.
       OUT-PROC SECTION.
       O1.
           RETURN SORT-FILE AT END GO TO O9.
           DISPLAY SORT-REC.
           GO TO O1.
       O9.
           EXIT.
       END PROGRAM RELTEST.
      *>--- test
      *> id: w85_l1_release_from_sender_available
      *> rules: [1985-GR-XI.4.2.4-4]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1_release_from_sender_available, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1985:XI.4.2.4 GR4 "After the execution of the RELEASE
      *>     statement is complete, the information in the area"
      *> ISO §2023:14.9.32.4 GR5 — RELEASE … FROM identifier-1: "After the execution of the RELEASE
      *> statement is complete, the information in the area referenced by identifier-1 is
      *> available". The sending area is read back AFTER each RELEASE and again after the SORT.
      *> DERIVATION — every expected line follows from the rule text, nothing from the compiler.
      *>  · SEND1 / SEND2 are GR5 itself: nothing between the MOVEs and the DISPLAY writes to
      *>    WS-SEND, and GR5 requires the RELEASE to leave identifier-1's area available, so each
      *>    DISPLAY shows exactly the eight bytes the preceding MOVEs put there.
      *>  · The SORTED lines are GR4 + §2023:14.9.40.4 GR8a: the FROM phrase is "equivalent to the
      *>    execution of the following statements in the order specified" — MOVE identifier-1 TO
      *>    record-name-1, then the same RELEASE without FROM — so both records reach the sort
      *>    carrying WS-SEND's content, and ASCENDING SRT-KEY returns "the record containing the
      *>    key data item with the lower value" first: AAA then BBB. This leg is what stops the
      *>    availability check above from passing vacuously on a RELEASE that transferred nothing.
      *>  · SEND3 is GR5 again, past the end of the input procedure: no statement in the output
      *>    procedure names WS-SEND, so it still holds the last value moved into it.
      *> The whole area is displayed inside [ ] so a trailing-blank difference cannot be trimmed
      *> away by the corpus runner's per-line trailing-space normalisation.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RLS0185.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRTF ASSIGN TO "l1rls01-sort.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SRTF.
       01 SRT-REC.
          05 SRT-KEY PIC X(3).
          05 SRT-TXT PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-SEND.
          05 WS-KEY PIC X(3).
          05 WS-TXT PIC X(5).
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           SORT SRTF ON ASCENDING KEY SRT-KEY
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           DISPLAY "SEND3=[" WS-SEND "]"
           DISPLAY "DONE"
           EXIT PROGRAM.
       FEED.
           MOVE "BBB" TO WS-KEY
           MOVE "bbbbb" TO WS-TXT
           RELEASE SRT-REC FROM WS-SEND
           DISPLAY "SEND1=[" WS-SEND "]"
           MOVE "AAA" TO WS-KEY
           MOVE "aaaaa" TO WS-TXT
           RELEASE SRT-REC FROM WS-SEND
           DISPLAY "SEND2=[" WS-SEND "]".
       DRAIN.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SRTF RECORD
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "SORTED=[" SRT-REC "]"
               END-RETURN
           END-PERFORM.
       END PROGRAM L1RLS0185.
      *>--- test
      *> id: pb5104-release-in-section-outside-every-procedure-85
      *> rules: [1985-SR-XI.4.2.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5104. §1985:XI.4.2.3 SR2: "A RELEASE statement may be used only within the
      *> range of an input procedure associated with a SORT statement for the file-name whose
      *> sort-merge file description entry contains record-name-1." SORT-A is named by a SORT
      *> (USING / OUTPUT PROCEDURE, no input procedure), and STRAY, which no procedure's range
      *> reaches, releases its record. Expected: COBOL7081 at 85 at that RELEASE. Fails if a
      *> RELEASE is accepted wherever its file is named by some SORT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5104ST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-A ASSIGN TO P5104SA.
           SELECT IN-F ASSIGN TO P5104SI.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-A.
       01  REC-A.
           05  KEY-A PIC X(3).
       FD  IN-F.
       01  IN-R PIC X(3).
       PROCEDURE DIVISION.
       MAIN-CTL SECTION.
       M1.
           SORT SORT-A ON ASCENDING KEY KEY-A
               USING IN-F
               OUTPUT PROCEDURE IS OUT-PROC.
           STOP RUN.
       STRAY SECTION.
       S1.
           RELEASE REC-A.
       OUT-PROC SECTION.
       O1.
           RETURN SORT-A AT END GO TO O9.
           DISPLAY KEY-A.
           GO TO O1.
       O9.
           EXIT.
      *>--- test
      *> id: pb5104-release-of-file-no-sort-names-85
      *> rules: [1985-SR-XI.4.2.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5104. §1985:XI.4.2.3 SR2: "A RELEASE statement may be used only within the
      *> range of an input procedure associated with a SORT statement for the file-name whose
      *> sort-merge file description entry contains record-name-1." IN-PROC releases REC-B, the
      *> record of SORT-B, a sort file no SORT statement names. Expected: COBOL7081 at 85 at the
      *> RELEASE REC-B. Fails if the file of the record is not asked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5104RL.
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
           RELEASE REC-B.
           MOVE "BBB" TO REC-A.
           RELEASE REC-A.
       OUT-PROC SECTION.
       O1.
           RETURN SORT-A AT END GO TO O9.
           DISPLAY KEY-A.
           GO TO O1.
       O9.
           EXIT.
      *>--- test
      *> id: pb5572-release-in-declarative-no-input-procedure-85
      *> rules: [1985-SR-XI.4.2.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5572. §1985:XI.4.2.3 SR2: "A RELEASE statement may be used only within the
      *> range of an input procedure associated with a SORT statement for the file-name whose
      *> sort-merge file description entry contains record-name-1." §1985:XI.4.4.4 GR7 puts in
      *> the range "all statements in declarative procedures that are executed as a result of"
      *> the range's statements, but no SORT names SORT-A with an input procedure, so the range
      *> is empty and the RELEASE in the declaratives is outside every range. Expected:
      *> COBOL7081 at 85 at the RELEASE REC-A. Fails if a declarative statement is not asked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5572RD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-A ASSIGN TO P5572SA.
           SELECT IN-F ASSIGN TO P5572MS.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-A.
       01  REC-A.
           05  KEY-A PIC X(3).
       FD  IN-F.
       01  IN-R PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IN-F.
       D2.
           MOVE "DDD" TO REC-A.
           RELEASE REC-A.
       END DECLARATIVES.
       M SECTION.
       M1.
           OPEN INPUT IN-F.
           STOP RUN.
      *>--- test
      *> id: pb5572_release_in_declarative_of_input_procedure_85
      *> rules: [1985-SR-XI.4.2.3-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5572. §1985:XI.4.4.4 GR7: the range of an input procedure "includes all
      *>   statements in declarative procedures that are executed as a result of" the
      *>   statements in it, so a RELEASE written in the declaratives is within the range of an
      *>   input procedure (§1985:XI.4.2.3 SR2) when that procedure's statements execute it.
      *>   IN-PROC opens IN-F, which does not exist; the unsuccessful OPEN executes D1, whose
      *>   RELEASE runs inside the range, then IN-PROC releases AAA. OUT-PROC returns both in
      *>   ascending KEY-A order. Expected output: AAA, then DDD. Fails if a declarative RELEASE
      *>   is refused where an input procedure for its file exists (COBOL7081).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5572RI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-A ASSIGN TO P5572SC.
           SELECT IN-F ASSIGN TO P5572MU.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-A.
       01  REC-A.
           05  KEY-A PIC X(3).
       FD  IN-F.
       01  IN-R PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IN-F.
       D2.
           MOVE "DDD" TO REC-A.
           RELEASE REC-A.
       END DECLARATIVES.
       M SECTION.
       M1.
           SORT SORT-A ON ASCENDING KEY KEY-A
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           EXIT PROGRAM.
       IN-PROC SECTION.
       I1.
           OPEN INPUT IN-F.
           MOVE "AAA" TO REC-A.
           RELEASE REC-A.
       OUT-PROC SECTION.
       O1.
           RETURN SORT-A AT END GO TO O9.
           DISPLAY KEY-A.
           GO TO O1.
       O9.
           EXIT.
       END PROGRAM PB5572RI.
      *>--- test
      *> id: pb5768-release-in-declarative-not-executable-from-range-85
      *> rules: [1985-SR-XI.4.2.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5768. The range of the SORT procedures includes "all
      *> statements in declarative procedures that are executed as a result
      *> of the execution of statements in the range" (§1985:XI.4.4.4 GR7;
      *> GR10 for an output procedure). The USE procedure D applies to F,
      *> and no statement of either procedure is an input-output statement
      *> on F or a CALL, so no statement of the range can execute D: its
      *> RELEASE is outside every range and is refused (COBOL7081), as
      *> where no procedure exists at all (kb/Work PB5572). Only the OPEN
      *> of F after the SORT can execute D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5768REL.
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
       D1. MOVE "DDD" TO RA. RELEASE RA. DISPLAY "T14 DECL".
       END DECLARATIVES.
       M SECTION.
       M1. SORT SA ON ASCENDING KEY KA INPUT PROCEDURE IN-P
           OUTPUT PROCEDURE OUT-P.
           OPEN INPUT F. DISPLAY "T14 FS " FS.
           STOP RUN.
       IN-P SECTION.
       I1. MOVE "ZZZ" TO RA. RELEASE RA.
       OUT-P SECTION.
       O1. RETURN SA AT END GO TO O9.
           DISPLAY "T14 " RA. GO TO O1.
       O9. EXIT.
      *>--- test
      *> id: pb5768_release_in_debugging_declarative_85
      *> rules: [1985-SR-XI.4.2.3-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5768. §1985:XI.4.4.4 GR7: the range of an input
      *> procedure includes "all statements in declarative procedures
      *> that are executed as a result of the execution of statements
      *> in the range of the input procedure", so a RELEASE in the
      *> declaratives is within the range (§1985:XI.4.2.3 SR2) when a
      *> statement of the range can execute its declarative
      *> (VersionConformancePass.DeclarativeExecutableFromRange).
      *> THE DEBUGGING ARM: under WITH DEBUGGING MODE the debugging
      *> section DBG runs "immediately before each execution of the
      *> named procedure" I1 (§1985:XV.3.2.4 GR3a), a paragraph of
      *> the input procedure, so its RELEASE is executed as a result
      *> of the range and is in it; the range holds no input-output
      *> statement and no CALL. Fails (COBOL7081 on the RELEASE in
      *> DBG) if a declarative other than a file or open-mode USE is
      *> held to the I-O-statement test.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5768DB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANY-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SA ASSIGN TO P5768SC.
       DATA DIVISION.
       FILE SECTION.
       SD  SA.
       01  RA.
           05 KA PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON I1.
       DB1. MOVE "DDD" TO RA. RELEASE RA.
       END DECLARATIVES.
       M SECTION.
       M1. SORT SA ON ASCENDING KEY KA INPUT PROCEDURE IN-P
           OUTPUT PROCEDURE OUT-P.
           EXIT PROGRAM.
       IN-P SECTION.
       I1. MOVE "ZZZ" TO RA. RELEASE RA.
       OUT-P SECTION.
       O1. RETURN SA AT END GO TO O9.
           DISPLAY "R " RA. GO TO O1.
       O9. EXIT.
       END PROGRAM PB5768DB.
