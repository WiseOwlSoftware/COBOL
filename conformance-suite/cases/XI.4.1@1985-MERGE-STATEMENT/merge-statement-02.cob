      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XI_4_1_4-13
      *> rules: [1985-GR-XI.4.1.4-13]
      *> accept: [85]
      *>---
      *> §1985:XI.4.1.4 GR13 (THE MERGE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSEG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "IN1".
           SELECT IN2 ASSIGN TO "IN2".
           SELECT MW ASSIGN TO "MW".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  R1 PIC X(3).
       FD  IN2.
       01  R2 PIC X(3).
       SD  MW.
       01  MREC.
           05  MK PIC X(3).
       PROCEDURE DIVISION.
       MAIN-CTL SECTION.
       M1.
           OPEN OUTPUT IN1.
           MOVE "AAA" TO R1.
           WRITE R1.
           MOVE "CCC" TO R1.
           WRITE R1.
           CLOSE IN1.
           OPEN OUTPUT IN2.
           MOVE "BBB" TO R2.
           WRITE R2.
           CLOSE IN2.
           MERGE MW ON ASCENDING KEY MK
               USING IN1 IN2
               OUTPUT PROCEDURE IS OUT-PROC.
           EXIT PROGRAM.
       OUT-PROC SECTION 60.
       O1.
           RETURN MW AT END GO TO O9.
           DISPLAY MK.
           GO TO O1.
       O9.
           EXIT.
       END PROGRAM MRGSEG.
      *>--- test
      *> id: g85_bf33_02
      *> rules: [1985-GR-XI.4.1.4-2, 1985-GR-XI.4.1.4-12]
      *> accept: [85]
      *>---
      *> §1985:XI.4.1.4 GR2 - a short record of file-name-2 or
      *> file-name-3 is space filled on the right when released to a
      *> fixed length SD (lines M-, MERGE ... OUTPUT PROCEDURE).
      *> §1985:XI.4.1.4 GR12 - a short SD record is space filled on the
      *> right when returned to a fixed length GIVING file (lines G-).
      *> The SD of the second MERGE is variable length, so each record
      *> keeps the size it was read with (§1985:XI.4.1.4 GR7) and is
      *> short until the GIVING transfer fills it. The USING files are
      *> RECORD IS VARYING ... DEPENDING ON, each WRITE sized by W-LEN
      *> (§1985:VII.3.8.4 GR10; §1985:XI.3.2.4 GR2 for the SD), and
      *> RECORD CONTAINS 6 CHARACTERS is fixed (§1985:VII.3.8.4 GR3).
      *> The Q filler past each DEPENDING ON size is never written.
      *> The M leg moves ALL "X" to the SD record area before each
      *> RETURN, so a RETURN that does not deliver a space filled
      *> 6-character record shows X (or low-values) after it. The G
      *> leg fails if a short GIVING record is not space filled: the
      *> fixed length readback then shifts the next record.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3302.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M1 ASSIGN TO "bf3302a.dat".
           SELECT M2 ASSIGN TO "bf3302b.dat".
           SELECT GFX ASSIGN TO "bf3302g.dat".
           SELECT SMF ASSIGN TO "bf3302f.tmp".
           SELECT SMV ASSIGN TO "bf3302v.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  M1
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON W-LEN.
       01  M1-REC PIC X(6).
       FD  M2
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON W-LEN.
       01  M2-REC PIC X(6).
       FD  GFX
           RECORD CONTAINS 6 CHARACTERS.
       01  GFX-REC PIC X(6).
       SD  SMF
           RECORD CONTAINS 6 CHARACTERS.
       01  SMF-REC.
           05  SMF-K PIC X.
           05  SMF-T PIC X(5).
       SD  SMV
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS.
       01  SMV-REC.
           05  SMV-K PIC X.
           05  SMV-T PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-LEN PIC 9.
       01  W-EOF PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT M1.
           MOVE "A1QQQQ" TO M1-REC.
           MOVE 2 TO W-LEN.
           WRITE M1-REC.
           MOVE "C123QQ" TO M1-REC.
           MOVE 4 TO W-LEN.
           WRITE M1-REC.
           CLOSE M1.
           OPEN OUTPUT M2.
           MOVE "B12QQQ" TO M2-REC.
           MOVE 3 TO W-LEN.
           WRITE M2-REC.
           MOVE "D12345" TO M2-REC.
           MOVE 6 TO W-LEN.
           WRITE M2-REC.
           CLOSE M2.
           MERGE SMF ON ASCENDING KEY SMF-K
               USING M1 M2
               OUTPUT PROCEDURE IS SHOW-M.
           MERGE SMV ON ASCENDING KEY SMV-K
               USING M1 M2
               GIVING GFX.
           OPEN INPUT GFX.
           MOVE "N" TO W-EOF.
           PERFORM UNTIL W-EOF = "Y"
               READ GFX
                   AT END MOVE "Y" TO W-EOF
                   NOT AT END DISPLAY "G-[" GFX-REC "]"
               END-READ
           END-PERFORM.
           CLOSE GFX.
           EXIT PROGRAM.
       SHOW-M.
           MOVE "N" TO W-EOF.
           PERFORM UNTIL W-EOF = "Y"
               MOVE ALL "X" TO SMF-REC
               RETURN SMF
                   AT END MOVE "Y" TO W-EOF
                   NOT AT END DISPLAY "M-[" SMF-REC "]"
               END-RETURN
           END-PERFORM.
       END PROGRAM G85BF3302.
      *>--- test
      *> id: w85_l1c18_merge_key_order_ties
      *> rules: [1985-GR-XI.4.1.4-3, 1985-GR-XI.4.1.4-4]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1c18_merge_key_order_ties, whose rows are the later
      *>   editions' successors of the 1985 rows named in `rules`.
      *>   §1985:XI.4.1.4 GR3 "The data-names following the word
      *>     KEY are listed from left to right in the"
      *>   §1985:XI.4.1.4 GR4 "When, according to the rules for
      *>     the comparison of operands in a relation condition,"
      *> ISO §2023:14.9.24.4 GR3/GR4 + §2023:14.9.24.3 SR8 — MERGE key order
      *> (major-to-minor, ASCENDING/DESCENDING transitive, KEY-phrase
      *> division irrelevant), equal-key return order across USING
      *> files, and THRU == THROUGH in the OUTPUT PROCEDURE range.
      *>
      *> GR3: "The data-names following the word KEY are listed from
      *> left to right in the MERGE statement in order of decreasing
      *> significance without regard to how they are divided into KEY
      *> phrases." a) ASCENDING: lowest to highest; b) DESCENDING:
      *> highest to lowest, "according to the rules for comparison of
      *> operands in a relation condition". "The words ASCENDING and
      *> DESCENDING are transitive across all occurrences of
      *> data-name-1 until another occurrence of the word ASCENDING or
      *> DESCENDING is encountered."
      *>   cite.py: OK  §2023:14.9.24.4 GR3  (General rules)
      *>   cite.py: OK  §2023:14.9.24.4 GR3b  (General rules)
      *> GR4: equal-key records: "a) Follows the order of the
      *> associated input files as specified in the MERGE statement.
      *> b) Is such that all records associated with one input file
      *> are returned prior to the return of records from another
      *> input file."
      *>   cite.py: OK  §2023:14.9.24.4 GR4a  (General rules)
      *>   cite.py: OK  §2023:14.9.24.4 GR4b  (General rules)
      *> SR8: "The words THROUGH and THRU are equivalent."
      *>   cite.py: OK  §2023:14.9.24.3 SR8  (Syntax rules)
      *> Numeric keys compare "with respect to the algebraic value of
      *> the operands regardless of the manner in which their usage is
      *> described".
      *>   cite.py: OK  §2023:8.8.4.2.4   (Comparison of numeric operands)
      *>
      *> Record = S-A X, S-B S9 (signed DISPLAY), S-C X, S-TAG X(4).
      *> Every input file is already in (A asc, B desc, C desc) order
      *> (GR6 is therefore not triggered):
      *>   F1: A 9 Z F1-1 / A 5 Q F1-2 / A -3 X F1-3 / B 5 A F1-4
      *>   F2: A 9 Z F2-1 / A 9 Z F2-2 / A 1 Z F2-3
      *>   F3: A 9 Z F3-1 / A 9 Y F3-2 / B 5 A F3-3 / B 5 A F3-4
      *> MERGE 1: ON ASCENDING KEY S-A ON DESCENDING KEY S-B S-C
      *>   (S-C descending by transitivity), OUTPUT PROCEDURE
      *>   OP-START THRU OP-END.
      *> MERGE 2: ON ASCENDING KEY S-A DESCENDING KEY S-B DESCENDING
      *>   KEY S-C -- the same key list divided into three KEY
      *>   phrases, so by GR3 the same sequence -- with THROUGH.
      *> Derivation of the 11 lines each merge shows:
      *>   A-group first (S-A ascending, GR3 a).  Within it S-B
      *>   descending (GR3 b): 9s, then 5, then 1, then -3 (algebraic,
      *>   §2023:8.8.4.2.4: -3 < 1, so a byte compare of the sign-carrying
      *>   digit would misplace it).  Among S-B = 9, S-C descending by
      *>   transitivity: Z before Y.  The four A 9 Z records tie on
      *>   every key: GR4 a) F1 before F2 before F3; GR4 b) F2's two
      *>   records both precede F3-1 (never interleaved).  B-group:
      *>   three B 5 A ties -> F1-4, then F3-3, F3-4 (GR4 a/b).
      *> The RETURN loop lives in OP-MID, strictly inside the range
      *> OP-START THRU/THROUGH OP-END, so a range that did not span
      *> all three paragraphs would show no records (SR8 + GR9).
      *> COUNT=11 each time: GR1, every record of the three files.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C18A85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1c18a1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "l1c18a2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "l1c18a3.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SM ASSIGN TO "l1c18as.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC        PIC X(7).
       FD  F2.
       01  F2-REC        PIC X(7).
       FD  F3.
       01  F3-REC        PIC X(7).
       SD  SM.
       01  SM-REC.
           05  S-A       PIC X.
           05  S-B       PIC S9.
           05  S-C       PIC X.
           05  S-TAG     PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  W-A       PIC X.
           05  W-B       PIC S9.
           05  W-C       PIC X.
           05  W-TAG     PIC X(4).
       01  EOF-SW        PIC X.
       01  D-B           PIC -9.
       01  CNT           PIC 99.
       01  CNT-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM BUILD-FILES.
           DISPLAY "M1 THRU".
           MERGE SM ON ASCENDING KEY S-A
                    ON DESCENDING KEY S-B S-C
               USING F1 F2 F3
               OUTPUT PROCEDURE IS OP-START THRU OP-END.
           MOVE CNT TO CNT-E
           DISPLAY "COUNT=" CNT-E.
           DISPLAY "M2 THROUGH".
           MERGE SM ASCENDING KEY S-A
                    DESCENDING KEY S-B
                    DESCENDING KEY S-C
               USING F1 F2 F3
               OUTPUT PROCEDURE IS OP-START THROUGH OP-END.
           MOVE CNT TO CNT-E
           DISPLAY "COUNT=" CNT-E.
           EXIT PROGRAM.
       OP-START.
           MOVE "N" TO EOF-SW.
           MOVE 0 TO CNT.
       OP-MID.
           PERFORM OP-RET UNTIL EOF-SW = "Y".
       OP-END.
           EXIT.
       OP-RET.
           RETURN SM
               AT END MOVE "Y" TO EOF-SW
               NOT AT END
                   ADD 1 TO CNT
                   MOVE S-B TO D-B
                   DISPLAY S-A " " D-B " " S-C " " S-TAG
           END-RETURN.
       BUILD-FILES.
           OPEN OUTPUT F1.
           MOVE "A" TO W-A MOVE 9 TO W-B MOVE "Z" TO W-C
           MOVE "F1-1" TO W-TAG WRITE F1-REC FROM WS-REC.
           MOVE "A" TO W-A MOVE 5 TO W-B MOVE "Q" TO W-C
           MOVE "F1-2" TO W-TAG WRITE F1-REC FROM WS-REC.
           MOVE "A" TO W-A MOVE -3 TO W-B MOVE "X" TO W-C
           MOVE "F1-3" TO W-TAG WRITE F1-REC FROM WS-REC.
           MOVE "B" TO W-A MOVE 5 TO W-B MOVE "A" TO W-C
           MOVE "F1-4" TO W-TAG WRITE F1-REC FROM WS-REC.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "A" TO W-A MOVE 9 TO W-B MOVE "Z" TO W-C
           MOVE "F2-1" TO W-TAG WRITE F2-REC FROM WS-REC.
           MOVE "A" TO W-A MOVE 9 TO W-B MOVE "Z" TO W-C
           MOVE "F2-2" TO W-TAG WRITE F2-REC FROM WS-REC.
           MOVE "A" TO W-A MOVE 1 TO W-B MOVE "Z" TO W-C
           MOVE "F2-3" TO W-TAG WRITE F2-REC FROM WS-REC.
           CLOSE F2.
           OPEN OUTPUT F3.
           MOVE "A" TO W-A MOVE 9 TO W-B MOVE "Z" TO W-C
           MOVE "F3-1" TO W-TAG WRITE F3-REC FROM WS-REC.
           MOVE "A" TO W-A MOVE 9 TO W-B MOVE "Y" TO W-C
           MOVE "F3-2" TO W-TAG WRITE F3-REC FROM WS-REC.
           MOVE "B" TO W-A MOVE 5 TO W-B MOVE "A" TO W-C
           MOVE "F3-3" TO W-TAG WRITE F3-REC FROM WS-REC.
           MOVE "B" TO W-A MOVE 5 TO W-B MOVE "A" TO W-C
           MOVE "F3-4" TO W-TAG WRITE F3-REC FROM WS-REC.
           CLOSE F3.
       END PROGRAM L1C18A85.
      *>--- test
      *> id: 1985-GR-XI_4_1_4-5
      *> rules: [1985-GR-XI.4.1.4-5]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:XI.4.1.4 GR5 (THE MERGE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGCOL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE IS SEQ-PGM.
       SPECIAL-NAMES.
           ALPHABET SEQ-PGM IS "B" "A" "C"
           ALPHABET SEQ-MRG IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgcol1.dat".
           SELECT F2 ASSIGN TO "mrgcol2.dat".
           SELECT SM ASSIGN TO "mrgcols.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC        PIC X(2).
       FD  F2.
       01  F2-REC        PIC X(2).
       SD  SM.
       01  SM-REC.
           05  S-KEY     PIC X.
           05  S-FILE    PIC X.
       WORKING-STORAGE SECTION.
       01  EOF-SW        PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE "C1" TO F1-REC WRITE F1-REC.
           MOVE "A1" TO F1-REC WRITE F1-REC.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "B2" TO F2-REC WRITE F2-REC.
           CLOSE F2.
           DISPLAY "COLLATING SEQUENCE PHRASE".
           MERGE SM ON ASCENDING KEY S-KEY
               COLLATING SEQUENCE IS SEQ-MRG
               USING F1 F2
               OUTPUT PROCEDURE IS OP-START THRU OP-END.
           OPEN OUTPUT F1.
           MOVE "B1" TO F1-REC WRITE F1-REC.
           MOVE "C1" TO F1-REC WRITE F1-REC.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "A2" TO F2-REC WRITE F2-REC.
           CLOSE F2.
           DISPLAY "PROGRAM COLLATING SEQUENCE".
           MERGE SM ON ASCENDING KEY S-KEY
               USING F1 F2
               OUTPUT PROCEDURE IS OP-START THRU OP-END.
           EXIT PROGRAM.
       OP-START.
           MOVE "N" TO EOF-SW.
       OP-MID.
           PERFORM OP-RET UNTIL EOF-SW = "Y".
       OP-END.
           EXIT.
       OP-RET.
           RETURN SM
               AT END MOVE "Y" TO EOF-SW
               NOT AT END DISPLAY SM-REC
           END-RETURN.
       END PROGRAM MRGCOL.
      *>--- test
      *> id: w85_1985-GR-XI_4_1_4-5b
      *> rules: [1985-GR-XI.4.1.4-5]
      *> accept: [85]
      *>---
      *> §1985:XI.4.1.4 GR5 (THE MERGE STATEMENT): "The
      *>   collating sequence that applies to the comparison
      *>   of the nonnumeric key data items specified is
      *>   determined at the beginning of the execution of the
      *>   MERGE statement in the following order of
      *>   precedence:" a. "First, the collating sequence
      *>   established by the COLLATING SEQUENCE phrase, if
      *>   specified, in that MERGE statement." b. "Second,
      *>   the collating sequence established as the program
      *>   collating sequence."
      *> The only sequence a portable program can fix for
      *>   every character is STANDARD-1 or STANDARD-2
      *>   (§1985:VI.4.5.4 GR4a: "the character code set or
      *>   collating sequence identified is that defined in
      *>   American National Standard X3.4-1977"): the 7-bit
      *>   code, whose ascending order is digits, then upper
      *>   case, then lower case. The native sequence of an
      *>   EBCDIC machine orders them lower case, upper case,
      *>   digits, so a MERGE that read the native sequence
      *>   would return a different order.
      *> This test, GR5a: the program collating sequence is
      *>   the literal alphabet LITSEQ, a < B < 1
      *>   (§1985:VI.4.5.4 GR4d: "The order in which the
      *>   literals appear in the ALPHABET clause specifies,
      *>   in ascending sequence, the ordinal number of the
      *>   character within the collating sequence being
      *>   specified."), but the MERGE names the STANDARD-1
      *>   alphabet in its COLLATING SEQUENCE phrase, which
      *>   takes precedence (GR5a over GR5b). The input files
      *>   are in STANDARD-1 order (1 a and B), so the merged
      *>   file holds 1 B a: 1Ba. Were the program collating
      *>   sequence applied, the result would be aB1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85MRGB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS LITSEQ.
       SPECIAL-NAMES.
           ALPHABET LITSEQ IS "a" "B" "1"
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MF ASSIGN TO "w85mrgb.tmp".
           SELECT F1 ASSIGN TO "w85mrgb1.dat".
           SELECT F2 ASSIGN TO "w85mrgb2.dat".
           SELECT F3 ASSIGN TO "w85mrgb3.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  MF.
       01  MREC.
           05  MKEY PIC X.
       FD  F1.
       01  F1-REC PIC X.
       FD  F2.
       01  F2-REC PIC X.
       FD  F3.
       01  F3-REC PIC X.
       WORKING-STORAGE SECTION.
       01  RESULT-LINE PIC X(6) VALUE SPACES.
       01  IX PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "1" TO F1-REC.
           WRITE F1-REC.
           MOVE "a" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "B" TO F2-REC.
           WRITE F2-REC.
           CLOSE F2.
           MERGE MF ON ASCENDING KEY MKEY
               COLLATING SEQUENCE IS ISO-SEQ
               USING F1 F2 GIVING F3.
           OPEN INPUT F3.
           PERFORM 3 TIMES
               ADD 1 TO IX
               READ F3 AT END MOVE "?" TO F3-REC END-READ
               MOVE F3-REC TO RESULT-LINE (IX:1)
           END-PERFORM.
           CLOSE F3.
           DISPLAY "M=" RESULT-LINE.
           EXIT PROGRAM.
       END PROGRAM W85MRGB.
      *>--- test
      *> id: 1985-GR-XI_4_1_4-6
      *> rules: [1985-GR-XI.4.1.4-6]
      *> accept: [85]
      *>---
      *> §1985:XI.4.1.4 GR6 (THE MERGE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO IN1FILE.
           SELECT IN2 ASSIGN TO IN2FILE.
           SELECT OUTF ASSIGN TO OUTFILE.
           SELECT WK ASSIGN TO WKFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(3).
       FD  IN2.
       01  IN2-REC PIC X(3).
       FD  OUTF.
       01  OUT-REC PIC X(3).
       SD  WK.
       01  WK-REC.
           05  WK-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1.
           MOVE "AAA" TO IN1-REC.
           WRITE IN1-REC.
           MOVE "CCC" TO IN1-REC.
           WRITE IN1-REC.
           CLOSE IN1.
           OPEN OUTPUT IN2.
           MOVE "BBB" TO IN2-REC.
           WRITE IN2-REC.
           MOVE "DDD" TO IN2-REC.
           WRITE IN2-REC.
           CLOSE IN2.
           MERGE WK ON ASCENDING KEY WK-KEY
               USING IN1 IN2
               GIVING OUTF.
           OPEN INPUT OUTF.
           PERFORM READ-PARA UNTIL EOF-FLAG = "Y".
           CLOSE OUTF.
           EXIT PROGRAM.
       READ-PARA.
           READ OUTF AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N"
               DISPLAY OUT-REC.
       END PROGRAM MRGTST.
