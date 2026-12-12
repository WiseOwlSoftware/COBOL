      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XI_4_4_4-7
      *> rules: [1985-GR-XI.4.4.4-7]
      *> accept: [85]
      *>---
      *> §1985:XI.4.4.4 GR7 (THE SORT STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTRNG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO SORTWK.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05  SR-KEY  PIC 9.
           05  SR-NAME PIC X(5).
       WORKING-STORAGE SECTION.
       01  SR-KEY-E PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SR-KEY
               INPUT PROCEDURE IS IN-SEC
               OUTPUT PROCEDURE IS OUT-SEC.
           EXIT PROGRAM.
       IN-SEC SECTION.
       IN-PARA.
           MOVE 3 TO SR-KEY.
           MOVE "CHARL" TO SR-NAME.
           PERFORM REL-PARA.
           MOVE 1 TO SR-KEY.
           MOVE "ALPHA" TO SR-NAME.
           PERFORM REL-PARA.
           MOVE 2 TO SR-KEY.
           MOVE "BRAVO" TO SR-NAME.
           PERFORM REL-PARA.
       OUT-SEC SECTION.
       OUT-PARA.
           RETURN SORT-FILE AT END GO TO OUT-END.
           MOVE SR-KEY TO SR-KEY-E
           DISPLAY SR-KEY-E " " SR-NAME.
           GO TO OUT-PARA.
       OUT-END.
           EXIT.
       REL-SEC SECTION.
       REL-PARA.
           RELEASE SORT-REC.
       END PROGRAM SRTRNG.
      *>--- test
      *> id: pb5628_release_in_called_contained_program_85
      *> rules: [1985-GR-XI.4.4.4-7, 1985-SR-XI.4.2.3-2, 1985-SR-X.4.6.3-1, 1985-GR-X.4.6.4-2]
      *> accept: [85]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB5628 - at COBOL-85 a RELEASE in a contained program that a CALL in the input procedure
      *> activates is in the input procedure's range, and a contained program may name a GLOBAL record of a
      *> file description entry that has no GLOBAL clause. THE RULES (cite.py --check, each OK):
      *>   §1985:XI.4.4.4 GR7 "The range includes all statements that are executed as the result of a
      *>     transfer of control by CALL, EXIT, GO TO, and PERFORM statements in the range of the input
      *>     procedure", so the RELEASE of P2N, which IN-P CALLs, is in the range §1985:XI.4.2.3 SR2 asks.
      *>   §1985:X.4.6.3 SR1 "The GLOBAL clause may be specified only in data description entries whose
      *>     level-number is 01 in the File Section or the Working-Storage Section, file description
      *>     entries, or report description entries": REC-A, a record of the SD, is GLOBAL (an SD takes no
      *>     GLOBAL clause), and §1985:X.4.6.4 GR2 "A statement in a program contained directly or indirectly
      *>     within a program which describes a global name may reference that name without describing it
      *>     again". 1985 has no rule tying a contained program's input-output statement to a GLOBAL FILE
      *>     (from COBOL-2002, §2002:13.16.25.2 SR3), so P2W's WRITE of OUT-R, the GLOBAL record of the
      *>     non-GLOBAL FD OUT-F, writes OUT-F.
      *> Expected: the three released records sorted (AAA, GGG, ZZZ), each an output line, and the record
      *> P2W wrote. Fails if either contained program's statement is refused or releases or writes nowhere.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5628M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-A ASSIGN TO "PB5628SA".
           SELECT SRT-OUT ASSIGN TO "PB5628SO".
           SELECT OUT-F ASSIGN TO "PB5628OF".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-A.
       01  REC-A IS GLOBAL.
           05  KEY-A PIC X(3).
       FD  SRT-OUT.
       01  SRT-R PIC X(3).
       FD  OUT-F.
       01  OUT-R IS GLOBAL PIC X(3).
       PROCEDURE DIVISION.
       M SECTION.
       M1. SORT SORT-A ON ASCENDING KEY KEY-A INPUT PROCEDURE IS IN-P
               GIVING SRT-OUT.
           OPEN INPUT SRT-OUT.
       M2. READ SRT-OUT AT END GO TO M3.
           DISPLAY "S " SRT-R. GO TO M2.
       M3. CLOSE SRT-OUT.
           OPEN OUTPUT OUT-F.
           CALL "P2W".
           CLOSE OUT-F.
           OPEN INPUT OUT-F.
           READ OUT-F AT END DISPLAY "NO RECORD".
           DISPLAY "W " OUT-R.
           CLOSE OUT-F.
           STOP RUN.
       IN-P SECTION.
       I1. MOVE "ZZZ" TO REC-A. RELEASE REC-A.
           CALL "P2N".
           MOVE "AAA" TO REC-A. RELEASE REC-A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2N.
       PROCEDURE DIVISION.
       N1. MOVE "GGG" TO REC-A. RELEASE REC-A.
           EXIT PROGRAM.
       END PROGRAM P2N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2W.
       PROCEDURE DIVISION.
       W1. MOVE "WWW" TO OUT-R. WRITE OUT-R.
           EXIT PROGRAM.
       END PROGRAM P2W.
       END PROGRAM PB5628M.
      *>--- test
      *> id: 1985-GR-XI_4_4_4-9
      *> rules: [1985-GR-XI.4.4.4-9]
      *> accept: [85]
      *>---
      *> §1985:XI.4.4.4 GR9 (THE SORT STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTUSE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO "INFILE".
           SELECT OUT-FILE ASSIGN TO "OUTFILE".
           SELECT SRT-FILE ASSIGN TO "SRTWORK".
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-REC PIC X(5).
       FD  OUT-FILE.
       01  OUT-REC PIC X(5).
       SD  SRT-FILE.
       01  SRT-REC.
           05 SRT-KEY PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN-FILE.
           MOVE "CHARL" TO IN-REC.
           WRITE IN-REC.
           MOVE "ALPHA" TO IN-REC.
           WRITE IN-REC.
           MOVE "BRAVO" TO IN-REC.
           WRITE IN-REC.
           CLOSE IN-FILE.
           SORT SRT-FILE ON ASCENDING KEY SRT-KEY
               USING IN-FILE GIVING OUT-FILE.
           OPEN INPUT OUT-FILE.
           READ OUT-FILE AT END DISPLAY "END".
           DISPLAY OUT-REC.
           READ OUT-FILE AT END DISPLAY "END".
           DISPLAY OUT-REC.
           READ OUT-FILE AT END DISPLAY "END".
           DISPLAY OUT-REC.
           READ OUT-FILE AT END DISPLAY "END".
           CLOSE OUT-FILE.
           OPEN INPUT IN-FILE.
           READ IN-FILE AT END DISPLAY "NONE".
           DISPLAY IN-REC.
           CLOSE IN-FILE.
           EXIT PROGRAM.
       END PROGRAM SRTUSE.
      *>--- test
      *> id: pb6767-critical-using-open-terminates-85
      *> rules: [1985-GR-XI.4.4.4-9, 1985-GR-XI.4.1.4-7]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6767 - COBOL-85: the implicit OPEN of a SORT or MERGE USING file ends with a CRITICAL status.
      *> §1985:XI.4.4.4 GR9 and §1985:XI.4.1.4 GR7: for each USING file "The initiation is performed as if an OPEN
      *> statement with the INPUT phrase had been executed", and the implicit functions "are performed such that any
      *> associated USE AFTER EXCEPTION/ERROR procedures are executed" (GR9, quoted). A USING file that does not exist
      *> ends that OPEN with '35', a critical status (§1985:IX.1.3.4: "any that begin with the digit 3 or 4"), and
      *> "the implementor determines what action is taken after the execution of any applicable USE AFTER STANDARD
      *> EXCEPTION procedure" (§1985:IX.1.3.4). The determination (docs/conformance/3/D-SORT-IMPLICIT-TRANSFERS.md (a),
      *> (e)): the SORT or MERGE is terminated, with or without a USE procedure, and the run unit goes on with the
      *> next statement (the file has a FILE STATUS clause). A terminated statement performs none of its remaining
      *> implicit functions, so the GIVING file is never opened and keeps the record the program seeded.
      *> Expected: the USE procedure runs once, for the failing OPEN, in the legs whose file has one (L2, L4); the
      *> status after the statement is the OPEN's '35' (no as-if CLOSE ran); OUT-G still holds "OLD" in every leg.
      *> A statement that went on after the failed OPEN would fail its as-if READ ('47') or write the GIVING file,
      *> and OUT-G would not hold "OLD" alone.
      *> Not a portable test (kb/Work PB6880): what the run unit does after a critical status is the implementor's
      *> (§1985:IX.1.3.4: "the implementor determines what action is taken after the execution of any applicable USE
      *> AFTER STANDARD EXCEPTION procedure"; §1985:C.2 item 43), so a conforming compiler may end the run at the failed
      *> OPEN and print none of these lines; the expectation is WiseOwl's determination, D-SORT-IMPLICIT-TRANSFERS (a), (e).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6767U85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRC-B ASSIGN TO "pb6767ub.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS SB-ST.
           SELECT MISS-N ASSIGN TO "pb6767u-never-written-n.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MN-ST.
           SELECT MISS-U ASSIGN TO "pb6767u-never-written-u.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MU-ST.
           SELECT OUT-G ASSIGN TO "pb6767ug.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS OG-ST.
           SELECT SRT-FILE ASSIGN TO "pb6767uw.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  SRC-B.
       01  SB-REC   PIC X(3).
       FD  MISS-N.
       01  MN-REC   PIC X(3).
       FD  MISS-U.
       01  MU-REC   PIC X(3).
       FD  OUT-G.
       01  OG-REC   PIC X(3).
       SD  SRT-FILE.
       01  SRT-REC  PIC X(3).
       WORKING-STORAGE SECTION.
       01  SB-ST    PIC XX.
       01  MN-ST    PIC XX.
       01  MU-ST    PIC XX.
       01  OG-ST    PIC XX.
       01  LEG      PIC XX.
       01  EOF-FLAG PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-MISS SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON MISS-U.
       D-MISS-P.
           DISPLAY LEG "-USE=" MU-ST.
       END DECLARATIVES.
       MAIN SECTION.
       SEED.
           OPEN OUTPUT SRC-B.
           MOVE "B" TO SB-REC.
           WRITE SB-REC.
           CLOSE SRC-B.
       LEG-1.
           MOVE "L1" TO LEG.
           PERFORM SEED-OUT.
           SORT SRT-FILE ON ASCENDING KEY SRT-REC
               USING MISS-N GIVING OUT-G.
           DISPLAY "L1-AFTER=" MN-ST.
           PERFORM SHOW-OUT.
       LEG-2.
           MOVE "L2" TO LEG.
           PERFORM SEED-OUT.
           SORT SRT-FILE ON ASCENDING KEY SRT-REC
               USING MISS-U GIVING OUT-G.
           DISPLAY "L2-AFTER=" MU-ST.
           PERFORM SHOW-OUT.
       LEG-3.
           MOVE "L3" TO LEG.
           PERFORM SEED-OUT.
           MERGE SRT-FILE ON ASCENDING KEY SRT-REC
               USING MISS-N SRC-B GIVING OUT-G.
           DISPLAY "L3-AFTER=" MN-ST.
           PERFORM SHOW-OUT.
       LEG-4.
           MOVE "L4" TO LEG.
           PERFORM SEED-OUT.
           MERGE SRT-FILE ON ASCENDING KEY SRT-REC
               USING MISS-U SRC-B GIVING OUT-G.
           DISPLAY "L4-AFTER=" MU-ST.
           PERFORM SHOW-OUT.
           EXIT PROGRAM.
       UTIL SECTION.
       SEED-OUT.
           OPEN OUTPUT OUT-G.
           MOVE "OLD" TO OG-REC.
           WRITE OG-REC.
           CLOSE OUT-G.
       SHOW-OUT.
           MOVE "N" TO EOF-FLAG.
           OPEN INPUT OUT-G.
           PERFORM UNTIL EOF-FLAG = "Y"
               READ OUT-G
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY LEG "-OUT=" OG-REC
               END-READ
           END-PERFORM.
           CLOSE OUT-G.
       END PROGRAM PB6767U85.
      *>--- test
      *> id: 1985-SR-XI_4_4_3-1
      *> rules: [1985-SR-XI.4.4.3-1]
      *> portable: unverified
      *>---
      *> §1985:XI.4.4.3 SR1 (THE SORT STATEMENT). A refusal: the rule
      *> forbids line 23 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2700 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTDCL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO INFILE.
           SELECT OUT-FILE ASSIGN TO OUTFILE.
           SELECT SRT-FILE ASSIGN TO SRTWORK.
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE LABEL RECORDS ARE STANDARD.
       01  IN-REC PIC X(10).
       FD  OUT-FILE LABEL RECORDS ARE STANDARD.
       01  OUT-REC PIC X(10).
       SD  SRT-FILE.
       01  SRT-REC.
           05 SRT-KEY PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IN-FILE.
       ERR-PARA.
           SORT SRT-FILE ON ASCENDING KEY SRT-KEY
               USING IN-FILE GIVING OUT-FILE.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: pb5274_sort_written_in_sort_merge_procedures
      *> rules: [1985-SR-XI.4.4.3-1, 1985-GR-XI.4.4.4-7, 1985-GR-XI.4.4.4-10, 1985-GR-XI.4.1.4-8]
      *> accept: [85]
      *>---
      *> kb/Work PB5274. A file SORT WRITTEN in an input or output
      *> procedure, on a path that never runs, is legal at 85.
      *> §1985:XI.4.4.3 SR1: "A SORT statement may appear anywhere in
      *> the Procedure Division except in the declarative portion."
      *> The procedure rules forbid only EXECUTING one: §1985:XI.4.4.4
      *> GR7 (input procedure) "must not cause the execution of any
      *> MERGE, RETURN, or SORT statement", GR10 (output procedure) and
      *> §1985:XI.4.1.4 GR8 (MERGE output procedure) "must not cause
      *> the execution of any MERGE, RELEASE, or SORT statement".
      *> The lexical ban is §2023:14.9.40.3 SR3, a COBOL-2023 rule
      *> (2002 and 2014 keep the 1985 placement rule); the 2023
      *> refusal is pb1139-sort-in-sort-procedure. A compiler that
      *> applies the 2023 ban at 85 refuses this program (COBOL2700)
      *> and fails; one that runs the guarded SORTs prints NESTED.
      *> Expected: the SORT returns AAA BBB in order, the MERGE
      *> returns CCC DDD in order, then DONE.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5274S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO PB5274SW.
           SELECT SG ASSIGN TO PB5274SG.
           SELECT FI ASSIGN TO PB5274FI.
           SELECT FJ ASSIGN TO PB5274FJ.
           SELECT FO ASSIGN TO PB5274FO.
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR PIC X(3).
       SD  SG.
       01  GR PIC X(3).
       FD  FI LABEL RECORDS ARE STANDARD.
       01  FIR PIC X(3).
       FD  FJ LABEL RECORDS ARE STANDARD.
       01  FJR PIC X(3).
       FD  FO LABEL RECORDS ARE STANDARD.
       01  FOR1 PIC X(3).
       WORKING-STORAGE SECTION.
       01  NEVER PIC X VALUE "N".
       PROCEDURE DIVISION.
       M SECTION.
       M1.
           OPEN OUTPUT FI. MOVE "CCC" TO FIR. WRITE FIR. CLOSE FI.
           OPEN OUTPUT FJ. MOVE "DDD" TO FJR. WRITE FJR. CLOSE FJ.
           SORT SF ON ASCENDING KEY SR
               INPUT PROCEDURE IS I-S
               OUTPUT PROCEDURE IS O-S.
           MERGE SG ON ASCENDING KEY GR
               USING FI FJ
               OUTPUT PROCEDURE IS MO-S.
           DISPLAY "DONE".
           EXIT PROGRAM.
       I-S SECTION.
       I1.
           MOVE "BBB" TO SR. RELEASE SR.
           MOVE "AAA" TO SR. RELEASE SR.
           IF NEVER = "Y"
               DISPLAY "NESTED"
               SORT SG ON ASCENDING KEY GR USING FI GIVING FO.
       O-S SECTION.
       O1.
           RETURN SF AT END GO TO O9.
           DISPLAY SR.
           IF NEVER = "Y"
               DISPLAY "NESTED"
               SORT SG ON ASCENDING KEY GR USING FI GIVING FO.
           GO TO O1.
       O9.
           EXIT.
       MO-S SECTION.
       MO1.
           RETURN SG AT END GO TO MO9.
           DISPLAY GR.
           IF NEVER = "Y"
               DISPLAY "NESTED"
               SORT SF ON ASCENDING KEY SR USING FI GIVING FO.
           GO TO MO1.
       MO9.
           EXIT.
       END PROGRAM PB5274S.
      *>--- test
      *> id: pb5731_sort_giving_format3_odo_smaller_than_smallest
      *> rules: [1985-SR-XI.4.4.3-10]
      *> portable: unverified
      *>---
      *> kb/Work PB5731. A refusal. §1985:VII.3.8.4 GR15 sizes the format 3
      *> records of G1 at their maximum (cite.py --check OK: "the sum of the
      *> maximum number of characters in any variable length item subordinate
      *> to the record"): G1R is 1 + 7 = 8 characters and G1S is 9. The
      *> record of SW is 5 characters, which §1985:XI.4.4.3 SR10 ("must not
      *> be less than the smallest record nor larger than the largest record
      *> described for file-name-3") refuses: 5 is less than 8. A compiler
      *> that sizes G1R at its minimum (2) accepts it and fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5731R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB5731R.TMP".
           SELECT U1 ASSIGN TO "PB5731R1.DAT".
           SELECT G1 ASSIGN TO "PB5731R2.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC XX.
          05 SX PIC X(3).
       FD U1.
       01 U1R PIC X(5).
       FD G1 RECORD CONTAINS 8 TO 9 CHARACTERS.
       01 G1R.
          05 GN PIC 9.
          05 GT PIC X OCCURS 1 TO 7 TIMES DEPENDING ON GN.
       01 G1S PIC X(9).
       PROCEDURE DIVISION.
       P0.
           SORT SW ASCENDING KEY SK
               USING U1 GIVING G1.
           STOP RUN.
      *>--- test
      *> id: pb5731_sort_sd_format3_odo_sized_at_maximum
      *> rules: [1985-SR-XI.4.4.3-10, 1985-SR-XI.4.4.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB5731. §1985:VII.3.8.4 GR15 sizes a format 3 record at the
      *> MAXIMUM of each variable length item (cite.py --check OK: "the sum
      *> of the maximum number of characters in any variable length item
      *> subordinate to the record"). SW describes SR = 1 + 5 = 6 characters
      *> and SR2 = 7, so its records are 6 and 7 characters. The GIVING file
      *> G1 allows 3 to 8, so §1985:XI.4.4.3 SR10 ("must not be less than the
      *> smallest record nor larger than the largest record described for
      *> file-name-3") is met; and the key SK of SR2, at positions 3 to 4,
      *> lies within the minimum record size x = 6 (SR4f: "where x equals
      *> the minimum record size specified for the file referenced by
      *> file-name-1").
      *> DERIVATION: the records are 5ABCDE and 3XYZ. Sorted on SN (the first
      *> character) ascending: 3XYZ before 5ABCDE. Sorted on SK (positions 3
      *> to 4: BC and YZ) ascending: 5ABCDE before 3XYZ.
      *> Fails if: the program is refused with COBOL1757 (SW sized at 2 to 7)
      *> or COBOL0874 (SK past a minimum of 2), or the order differs.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5731S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB5731S.TMP".
           SELECT U1 ASSIGN TO "PB5731S1.DAT".
           SELECT G1 ASSIGN TO "PB5731S2.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW RECORD CONTAINS 6 TO 7 CHARACTERS.
       01 SR.
          05 SN PIC 9.
          05 ST PIC X OCCURS 1 TO 5 TIMES DEPENDING ON SN.
       01 SR2.
          05 SA PIC XX.
          05 SK PIC XX.
          05 SC PIC XXX.
       FD U1.
       01 U1R PIC X(6).
       FD G1 RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS.
       01 G1R PIC X(8).
       WORKING-STORAGE SECTION.
       01 EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT U1.
           MOVE "5ABCDE" TO U1R. WRITE U1R.
           MOVE "3XYZ  " TO U1R. WRITE U1R.
           CLOSE U1.
           SORT SW ASCENDING KEY SN
               USING U1 GIVING G1.
           PERFORM SHOW.
           SORT SW ASCENDING KEY SK
               USING U1 GIVING G1.
           PERFORM SHOW.
           EXIT PROGRAM.
       SHOW.
           MOVE "N" TO EOF-SW.
           OPEN INPUT G1.
           PERFORM UNTIL EOF-SW = "Y"
               READ G1 AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY "[" G1R (1:6) "]"
               END-READ
           END-PERFORM.
           CLOSE G1.
       END PROGRAM PB5731S.
      *>--- test
      *> id: pb6682_sort_key_past_record_contains_minimum
      *> rules: [1985-SR-XI.4.4.3-4]
      *>---
      *> kb/Work PB6682, the SORT arm of pb6682_prime_key_past_record_contains_minimum. §1985:XI.4.4.3 SR4f (cite.py OK):
      *> "where x equals the minimum record size specified for the file referenced by file-name-1".
      *> §1985:VII.3.8.4 GR14 (cite.py OK) makes the minimum of a format 3 RECORD clause its integer-4, here 6, so the key
      *> SK at positions 7 to 10 of SR2 is past it (SR holds 6 characters when its table has one occurrence and no SK).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6682SK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB6682SK.TMP".
           SELECT U1 ASSIGN TO "PB6682SK1.DAT".
           SELECT G1 ASSIGN TO "PB6682SK2.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW RECORD CONTAINS 6 TO 14 CHARACTERS.
       01 SR.
          05 SN PIC 9(5).
          05 ST PIC X OCCURS 1 TO 9 TIMES DEPENDING ON SN.
       01 SR2.
          05 SA PIC X(6).
          05 SK PIC X(4).
       FD U1.
       01 U1R PIC X(10).
       FD G1 RECORD IS VARYING IN SIZE FROM 5 TO 15 CHARACTERS.
       01 G1R PIC X(15).
       PROCEDURE DIVISION.
       P0.
           SORT SW ASCENDING KEY SK
               USING U1 GIVING G1.
           STOP RUN.
      *>--- test
      *> id: pb6770_sort_key_past_smallest_record_under_record_contains
      *> rules: [1985-SR-XI.4.4.3-4]
      *>---
      *> kb/Work PB6770, the SORT arm of
      *> pb6770_prime_key_past_smallest_record_under_record_contains.
      *> §1985:XI.4.4.3 SR4f (cite.py OK): "where x equals the minimum
      *> record size specified for the file referenced by file-name-1".
      *> §1985:VII.3.8.4 GR14 (cite.py OK): "the size of each data record is
      *> completely defined in the record description entry", so the minimum
      *> is the smaller of integer-4 (30) and the smallest record described
      *> (SR, 10): 10, and SK at positions 21 to 25 of SR2 is past it.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6770SK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB6770SK.TMP".
           SELECT U1 ASSIGN TO "PB6770SK1.DAT".
           SELECT G1 ASSIGN TO "PB6770SK2.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW RECORD CONTAINS 30 TO 50 CHARACTERS.
       01 SR PIC X(10).
       01 SR2.
          05 FILLER PIC X(20).
          05 SK PIC X(5).
          05 FILLER PIC X(25).
       FD U1 RECORD IS VARYING IN SIZE FROM 10 TO 50 CHARACTERS.
       01 U1R PIC X(50).
       FD G1 RECORD IS VARYING IN SIZE FROM 10 TO 50 CHARACTERS.
       01 G1R PIC X(50).
       PROCEDURE DIVISION.
       P0.
           SORT SW ASCENDING KEY SK
               USING U1 GIVING G1.
           STOP RUN.
      *>--- test
      *> id: pb6827_sort_release_odo_record_key_past_minimum
      *> rules: [1985-SR-XI.4.4.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB6827. SD SW RECORD CONTAINS 57 TO 60 over SR1 (X(5), N, a
      *> table OCCURS 1 TO 10 DEPENDING ON N) and SR2 (60, the key SK at
      *> positions 20 to 24). §1985:VII.3.8.4 GR15 sizes SR1 at 57 (kb/Work
      *> PB5731), so x of §1985:XI.4.4.3 SR4f is 57 and SK is legal. The input
      *> procedure RELEASEs SR1 at N = 1 (12 characters) with SK set in the
      *> record area; the RELEASE sends it no shorter than 57, so the record
      *> carries the SK it is to be sorted on. All cite.py --check OK.
      *> DERIVATION: released KEY03, KEY01, KEY02; sorted ascending on SK:
      *> KEY01 (AAAAA 01 XXXXX), KEY02 (BBBBB 01 YYYYY), KEY03 (CCCCC 01
      *> ZZZZZ), each 57 characters in G1, positions 13 to 19 spaces.
      *> Fails if: the program is refused with COBOL0874, or the records come
      *> out in release order (sorted on spaces) or without their keys.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6827SR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB6827SR.TMP".
           SELECT G1 ASSIGN TO "PB6827SR.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW RECORD CONTAINS 57 TO 60 CHARACTERS.
       01  SR1.
           05  XX PIC X(5).
           05  N PIC 99.
           05  T PIC X(5) OCCURS 1 TO 10 DEPENDING ON N.
       01  SR2.
           05  FILLER PIC X(19).
           05  SK PIC X(5).
           05  FILLER PIC X(36).
       FD  G1 RECORD CONTAINS 57 TO 60 CHARACTERS.
       01  G1R PIC X(60).
       01  G1S PIC X(57).
       WORKING-STORAGE SECTION.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SW ASCENDING KEY SK
               INPUT PROCEDURE IS IP GIVING G1.
           OPEN INPUT G1.
           PERFORM UNTIL EOF-SW = "Y"
               READ G1 AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY "[" G1S (1:24) "]"
               END-READ
           END-PERFORM.
           CLOSE G1.
           EXIT PROGRAM.
       IP.
           MOVE SPACES TO SR2.
           MOVE "KEY03" TO SK.
           MOVE "CCCCC" TO XX.
           MOVE 1 TO N.
           MOVE "ZZZZZ" TO T (1).
           RELEASE SR1.
           MOVE SPACES TO SR2.
           MOVE "KEY01" TO SK.
           MOVE "AAAAA" TO XX.
           MOVE 1 TO N.
           MOVE "XXXXX" TO T (1).
           RELEASE SR1.
           MOVE SPACES TO SR2.
           MOVE "KEY02" TO SK.
           MOVE "BBBBB" TO XX.
           MOVE 1 TO N.
           MOVE "YYYYY" TO T (1).
           RELEASE SR1.
       END PROGRAM PB6827SR.
      *>--- test
      *> id: 1985-SR-XI_4_4_3-6
      *> rules: [1985-SR-XI.4.4.3-6]
      *> portable: unverified
      *>---
      *> §1985:XI.4.4.3 SR6 (THE SORT STATEMENT). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTSR6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO SRTWK.
           SELECT IN-F ASSIGN TO INFILE.
           SELECT OUT-F ASSIGN TO OUTFILE.
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR.
           05 SK PIC X(5).
       FD  IN-F LABEL RECORDS ARE STANDARD.
       01  IN-REC PIC X(5).
       FD  OUT-F LABEL RECORDS ARE STANDARD.
       01  OUT-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SF ON ASCENDING KEY SK USING SF GIVING OUT-F.
           STOP RUN.
