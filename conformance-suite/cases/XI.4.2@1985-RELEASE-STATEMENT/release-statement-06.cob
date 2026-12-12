      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5768_release_in_declarative_reached_by_call_85
      *> rules: [1985-SR-XI.4.2.3-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5768. §1985:XI.4.4.4 GR7: the range of an input
      *> procedure includes "all statements in declarative procedures
      *> that are executed as a result of the execution of statements
      *> in the range of the input procedure", so a RELEASE in the
      *> declaratives is within the range (§1985:XI.4.2.3 SR2) when a
      *> statement of the range can execute its declarative
      *> (VersionConformancePass.DeclarativeExecutableFromRange).
      *> THE CALL ARM: the range's only reach to the GLOBAL USE ON F
      *> is CALL "SUBP", whose OPEN INPUT F of an absent file fails
      *> (35) and executes D1, whose RELEASE is then in the range.
      *> Fails (COBOL7081 on the RELEASE in D1) if a CALL in the range
      *> is not counted as able to execute the declarative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5768CA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SA ASSIGN TO P5768SC.
           SELECT F ASSIGN TO "pb5768ca-absent.dat" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       SD  SA.
       01  RA.
           05 KA PIC X(3).
       FD  F IS GLOBAL.
       01  FR PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS PIC XX IS GLOBAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D1. MOVE "DDD" TO RA. RELEASE RA.
       END DECLARATIVES.
       M SECTION.
       M1. SORT SA ON ASCENDING KEY KA INPUT PROCEDURE IN-P
           OUTPUT PROCEDURE OUT-P.
           EXIT PROGRAM.
       IN-P SECTION.
       I1. MOVE "ZZZ" TO RA. RELEASE RA.
           CALL "SUBP".
       OUT-P SECTION.
       O1. RETURN SA AT END GO TO O9.
           DISPLAY "R " RA. GO TO O1.
       O9. EXIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION.
       S1. OPEN INPUT F. DISPLAY "SUB " FS. EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM PB5768CA.
      *>--- test
      *> id: pb6008-release-in-unreached-section-after-85
      *> rules: [1985-SR-XI.4.2.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB6008 - the RELEASE sibling of
      *> pb6008-return-in-unreached-section-after-85. "A RELEASE
      *> statement may be used only within the range of an input
      *> procedure associated with a SORT statement" for its file
      *> (§1985:XI.4.2.3 SR2). The input procedure IN-PROC leaves its
      *> first paragraph by GO TO I-END, its last paragraph, where the
      *> return mechanism ends it (§1985:XI.4.4.4 GR8). No path of the
      *> range reaches section REL-SEC, written after the procedures,
      *> so its RELEASE is outside every range. Refused COBOL7081.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6008RL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-A ASSIGN TO P6008RL.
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
           STOP RUN.
       IN-PROC SECTION.
       I1.
           MOVE "AAA" TO REC-A.
           RELEASE REC-A.
           GO TO I-END.
       I-END.
           EXIT.
       OUT-PROC SECTION.
       O1.
           RETURN SORT-A AT END GO TO O9.
           DISPLAY KEY-A.
           GO TO O1.
       O9.
           EXIT.
       REL-SEC SECTION.
       R1.
           MOVE "BBB" TO REC-A.
           RELEASE REC-A.
      *>--- test
      *> id: pb5628-release-in-contained-program-outside-range-85
      *> rules: [1985-SR-XI.4.2.3-2, 1985-GR-XI.4.4.4-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5628 - the control of pb5628_release_in_called_contained_program_85. §1985:XI.4.2.3 SR2:
      *> "A RELEASE statement may be used only within the range of an input procedure associated with a
      *> SORT statement for the file-name whose sort-merge file description entry contains record-name-1."
      *> The contained program P3N releases the GLOBAL record of SORT-A, but the only CALL of P3N is in the
      *> main body, after the SORT, so no CALL in an input procedure's range reaches it (§1985:XI.4.4.4 GR7).
      *> Expected: COBOL7081 at 85 at that RELEASE. Fails if every contained program is taken into the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5628R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-A ASSIGN TO "PB5628RA".
           SELECT SRT-OUT ASSIGN TO "PB5628RO".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-A.
       01  REC-A IS GLOBAL.
           05  KEY-A PIC X(3).
       FD  SRT-OUT.
       01  SRT-R PIC X(3).
       PROCEDURE DIVISION.
       M SECTION.
       M1. SORT SORT-A ON ASCENDING KEY KEY-A INPUT PROCEDURE IS IN-P
               GIVING SRT-OUT.
           CALL "P3N".
           STOP RUN.
       IN-P SECTION.
       I1. MOVE "AAA" TO REC-A. RELEASE REC-A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3N.
       PROCEDURE DIVISION.
       N1. MOVE "GGG" TO REC-A. RELEASE REC-A.
           EXIT PROGRAM.
       END PROGRAM P3N.
       END PROGRAM PB5628R.
      *>--- test
      *> id: pb5104_release_return_in_performed_range_85
      *> rules: [1985-SR-XI.4.2.3-2, 1985-SR-XI.4.3.3-3]
      *> accept: [85]
      *>---
      *> kb/Work PB5104. The range of an input or output procedure
      *>   "includes all statements that are executed as the result of
      *>   a transfer of control by CALL, EXIT, GO TO, and PERFORM
      *>   statements in the range" (§1985:XI.4.4.4 GR7, GR10), so a
      *>   RELEASE in a paragraph the input procedure PERFORMs and a
      *>   RETURN in a paragraph its output procedure PERFORMs are
      *>   within the range of the SORT that names SORT-A, wherever
      *>   the paragraphs are written. Expected output: the sorted
      *>   records AAA BBB CCC. Fails if the rule is asked of the
      *>   text of the procedure only (a refusal of REL-IT or RET-IT).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5104PF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-A ASSIGN TO P5104WC.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-A.
       01  REC-A.
           05  KEY-A PIC X(3).
       WORKING-STORAGE SECTION.
       01  MORE PIC X VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-CTL SECTION.
       M1.
           SORT SORT-A ON ASCENDING KEY KEY-A
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           EXIT PROGRAM.
       IN-PROC SECTION.
       I1.
           MOVE "CCC" TO REC-A.
           PERFORM REL-IT.
           MOVE "AAA" TO REC-A.
           PERFORM REL-IT.
           MOVE "BBB" TO REC-A.
           PERFORM REL-IT.
       OUT-PROC SECTION.
       O1.
           PERFORM RET-IT UNTIL MORE = "N".
       HELPERS SECTION.
       REL-IT.
           RELEASE REC-A.
       RET-IT.
           RETURN SORT-A AT END MOVE "N" TO MORE
               NOT AT END DISPLAY KEY-A.
       END PROGRAM PB5104PF.
      *>--- test
      *> id: pb5104_release_return_through_goto_85
      *> rules: [1985-SR-XI.4.2.3-2, 1985-SR-XI.4.3.3-3]
      *> accept: [85]
      *>---
      *> kb/Work PB5104. §1985:XI.4.4.4 GR7: the range of the input procedure
      *>   includes all statements executed as the result of a transfer of
      *>   control by GO TO in the range. G1 (in IN-PROC) is a GO TO that
      *>   M1 ALTERs, BEFORE the SORT, to REL-IT, a paragraph written
      *>   outside IN-PROC; the RELEASE there executes in the range. The
      *>   output procedure reaches its RETURN (in HELPERS) by a plain
      *>   GO TO. Expected output: BBB. Fails if a GO TO is not followed,
      *>   or an ALTER outside the range is not (COBOL7081 at either).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5104GT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-A ASSIGN TO P5104GT.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-A.
       01  REC-A.
           05  KEY-A PIC X(3).
       PROCEDURE DIVISION.
       MAIN-CTL SECTION.
       M1.
           ALTER G1 TO PROCEED TO REL-IT.
           SORT SORT-A ON ASCENDING KEY KEY-A
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           EXIT PROGRAM.
       REL-IT.
           MOVE "BBB" TO REC-A.
           RELEASE REC-A.
           GO TO I-END.
       IN-PROC SECTION.
       G1.
           GO TO I-DEFAULT.
       I-DEFAULT.
           MOVE "AAA" TO REC-A.
           RELEASE REC-A.
       I-END.
           EXIT.
       OUT-PROC SECTION.
       O1.
           GO TO RET-IT.
       O9.
           EXIT.
       HELPERS SECTION.
       RET-IT.
           RETURN SORT-A AT END GO TO O9.
           DISPLAY KEY-A.
           GO TO RET-IT.
       END PROGRAM PB5104GT.
      *>--- test
      *> id: 1985-SR-XI_4_2_3-3
      *> rules: [1985-SR-XI.4.2.3-3]
      *> portable: unverified
      *>---
      *> §1985:XI.4.2.3 SR3 (THE RELEASE STATEMENT). A refusal: the rule
      *> forbids line 23 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6827 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO SORTWK.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05  SORT-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-SECT SECTION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-SECT
               OUTPUT PROCEDURE IS OUT-SECT.
           STOP RUN.
       IN-SECT SECTION.
       IN-PARA.
           RELEASE SORT-REC FROM SORT-REC.
       OUT-SECT SECTION.
       OUT-PARA.
           RETURN SORT-FILE AT END CONTINUE.
      *>--- test
      *> id: pb5486-release-from-function-cites-1985
      *> rules: [1985-SR-XI.4.2.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5486: 1985 states the FROM function rule.
      *> §1985:XI.4.2.3 SR3 (as amended by X3.23a-1989): "If
      *> identifier-1 is a function-identifier, it must reference an
      *> alphanumeric function." RELEASE FROM the integer function
      *> LENGTH is refused COBOL1914 at 85, citing the sort-merge
      *> module's rule, not the 2023 SR2 wording.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5486S1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB5486S1.SRT".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR PIC X(4).
       PROCEDURE DIVISION.
       M0 SECTION.
       M1.
           SORT SF ON ASCENDING KEY SR
               INPUT PROCEDURE IS I0
               OUTPUT PROCEDURE IS O0.
           STOP RUN.
       I0 SECTION.
       I1.
           RELEASE SR FROM FUNCTION LENGTH("AB").
       O0 SECTION.
       O1.
           RETURN SF AT END CONTINUE END-RETURN.
