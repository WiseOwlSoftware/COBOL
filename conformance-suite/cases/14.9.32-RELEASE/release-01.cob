      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5217_release_beside_odo_record
      *> rules: [GR-14.9.32.4-2, GR-14.9.32.4-6]
      *> accept: [85]
      *>---
      *> kb/Work PB5217 - a RELEASE into a sort file one of whose record
      *> descriptions holds an OCCURS DEPENDING ON table (the RELEASE arm
      *> of pb5217_write_beside_odo_record). Every record of SW shares
      *> one area, so S-R's DEPENDING item sizes S-R alone: its current
      *> extent is not the area's, nor S-R4's.
      *>
      *> SW has no RECORD clause, so its records are fixed length 10,
      *> the largest record (docs/CONFORMANCE DOC-A.1-147). A RELEASE of
      *> a record shorter than that releases 10 bytes (14.9.32.4 GR2);
      *> the bytes past record-name-1 are undefined by GR6, and here are
      *> the record area's at those positions (docs/CONFORMANCE.md 3,
      *> D-WRT1). The key SK is at positions 5-8, past S-R's current
      *> extent of 5 when N = 1, so it sorts only if released whole.
      *>
      *> EXPECTED VALUES (derived from the rules, not from a run):
      *>   S-R4 aaaaKEY3, bbbbKEY1, ccccKEY2 released at N = 1, then S-R
      *>   at N = 1 after ddddKEY0zz was moved to it at N = 6: S-R is 5
      *>   bytes (13.18.43.4 GR13 c), the area holds EY0zz past it.
      *>   Returned in ascending SK (14.9.40.4 GR8 a): KEY0 dddd,
      *>   KEY1 bbbb, KEY2 cccc, KEY3 aaaa, then AT END.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5217RL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb5217rl-w.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  S-R.
           05 S-RK PIC X(4).
           05 S-RT PIC X OCCURS 1 TO 6 DEPENDING ON N.
       01  S-R4.
           05 S-A PIC X(4).
           05 SK  PIC X(4).
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SW ON ASCENDING KEY SK
               INPUT PROCEDURE IS IP
               OUTPUT PROCEDURE IS OP.
           EXIT PROGRAM.
       IP.
           MOVE 1 TO N.
           MOVE "aaaaKEY3" TO S-R4.
           RELEASE S-R4.
           MOVE "bbbbKEY1" TO S-R4.
           RELEASE S-R4.
           MOVE "ccccKEY2" TO S-R4.
           RELEASE S-R4.
           MOVE 6 TO N.
           MOVE "ddddKEY0zz" TO S-R.
           MOVE 1 TO N.
           RELEASE S-R.
       OP.
           PERFORM 5 TIMES
               RETURN SW AT END DISPLAY "EOF"
                   NOT AT END DISPLAY SK " " S-A
               END-RETURN
           END-PERFORM.
       END PROGRAM PB5217RL.
      *>--- test
      *> id: l1_release_same_record_area
      *> rules: [GR-14.9.32.4-3]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:14.9.32.4 GR3 — RELEASE under SAME RECORD AREA: the released logical record STAYS
      *> available in the record area (the "unless … SAME RECORD AREA clause" branch of sentence 1)
      *> and is ALSO available as a record of the other file named in that clause (sentence 2).
      *> DERIVATION — every expected line follows from the rule text, nothing from the compiler.
      *>  · §2023:12.4.6.4.4 GR2: a record-area format SAME clause makes the listed files "share a
      *>    memory area for processing the current logical record … equivalent to an implicit
      *>    redefinition of the area with records aligned on the leftmost byte position", and the
      *>    area is available "when any file connector referenced by file-name-1, file-name-2, …
      *>    is open" — hence OUTF is opened before the SORT and stays open across both phases.
      *>  · §2023:14.9.32.4 GR3 sentence 1: because SRTF is named in a SAME RECORD AREA clause, the
      *>    release does NOT withdraw the record — SRT-REC still reads the eight bytes released
      *>    (R1-SRT / R2-SRT).
      *>  · §2023:14.9.32.4 GR3 sentence 2: the same logical record is available as a record of the
      *>    other file referenced in that clause — OUT-REC reads the identical eight bytes
      *>    (R1-OUT / R2-OUT), leftmost-aligned, so OUT-KEY/OUT-TXT overlay SRT-KEY/SRT-TXT.
      *>  · §2023:14.9.32.4 GR2 + §2023:14.9.40.4 GR8a + §2023:14.9.34.4 GR3: the records really were released
      *>    to the sort, so the output procedure returns them by ASCENDING SRT-KEY — "the record
      *>    containing the key data item with the lower value is returned first" — AAA then BBB.
      *>    Without this leg a compiler that made RELEASE a no-op would still pass the two
      *>    availability checks above.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RSR01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRTF ASSIGN TO "l1rsr01-sort.dat".
           SELECT OUTF ASSIGN TO "l1rsr01-out.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME RECORD AREA FOR SRTF OUTF.
       DATA DIVISION.
       FILE SECTION.
       SD SRTF.
       01 SRT-REC.
          05 SRT-KEY PIC X(3).
          05 SRT-TXT PIC X(5).
       FD OUTF.
       01 OUT-REC.
          05 OUT-KEY PIC X(3).
          05 OUT-TXT PIC X(5).
       WORKING-STORAGE SECTION.
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
      *> OUTF open => the shared record area is available to the runtime element (12.4.6.4.4 GR2).
           OPEN OUTPUT OUTF
           SORT SRTF ON ASCENDING KEY SRT-KEY
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           CLOSE OUTF
           DISPLAY "DONE"
           EXIT PROGRAM.
       FEED.
           MOVE "BBB" TO SRT-KEY
           MOVE "bbbbb" TO SRT-TXT
           RELEASE SRT-REC
           DISPLAY "R1-SRT=[" SRT-REC "]"
           DISPLAY "R1-OUT=[" OUT-REC "]"
           MOVE "AAA" TO SRT-KEY
           MOVE "aaaaa" TO SRT-TXT
           RELEASE SRT-REC
           DISPLAY "R2-SRT=[" SRT-REC "]"
           DISPLAY "R2-OUT=[" OUT-REC "]".
       DRAIN.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SRTF RECORD
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       DISPLAY "SORTED=[" SRT-REC "]"
                       WRITE OUT-REC
               END-RETURN
           END-PERFORM.
       END PROGRAM L1RSR01.
      *>--- test
      *> id: pb5077-release-from-own-record-area
      *> rules: [GR-14.9.32.4-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5077 - 1985:XI.4.2.3 SR3: "Record-name-1 and identifier-1 must not reference the same storage area." (cite.py: OK);
      *>   2002:14.8.30.2 SR2 says the same with "shall".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5077N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB5077N4.SRT".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR.
           05  SK PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-SECT SECTION.
       MAIN-PARA.
           SORT SF ASCENDING KEY SK
               INPUT PROCEDURE IS IN-SECT
               OUTPUT PROCEDURE IS OUT-SECT.
           STOP RUN.
       IN-SECT SECTION.
       IN-PARA.
           MOVE "BBBB" TO SK.
           RELEASE SR FROM SR.
       OUT-SECT SECTION.
       OUT-PARA.
           RETURN SF AT END DISPLAY "E".
      *>--- test
      *> id: pb5412-release-from-record-area-refmod
      *> rules: [GR-14.9.32.4-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5412 - 1985:XI.4.2.3 SR3: "Record-name-1 and identifier-1
      *>   must not reference the same storage area." SR (1:) is the whole
      *>   of SR (2023:8.4.3.3.4 GR5c: the slice runs to the rightmost
      *>   position); refused COBOL6827 at 85 and 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5412N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB5412N2.SRT".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR.
           05 SK PIC X(4).
       PROCEDURE DIVISION.
       M0 SECTION.
       M1.
           SORT SF ON ASCENDING KEY SK
               INPUT PROCEDURE IS I0
               OUTPUT PROCEDURE IS O0.
           STOP RUN.
       I0 SECTION.
       I1.
           MOVE "AAAA" TO SR.
           RELEASE SR FROM SR (1:).
       O0 SECTION.
       O1.
           RETURN SF AT END CONTINUE END-RETURN.
      *>--- test
      *> id: l1_release_from_sender_available
      *> rules: [SR-14.9.32.3-1, GR-14.9.32.4-5]
      *> accept: [85, 2002, 2023]
      *>---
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
       PROGRAM-ID. L1RLS01.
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
       END PROGRAM L1RLS01.
      *>--- test
      *> id: pb347_record_name_identity
      *> rules: [SR-14.9.32.3-1, SR-14.9.35.3-1, SR-14.9.51.3-1, SR-14.9.51.3-5, FMT-14.9.32.2]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO 1989:2023 §2023:14.9.32.3 SR1 / §2023:14.9.51.3 SR5 / §2023:14.9.35.3 SR1 - the ACCEPT side of the
      *> record-name-1 operand rule: the operand IS a logical record of a file description entry, and all
      *> three rules end "and it may be qualified", so the OF form binds. Each RELEASE releases exactly the
      *> record named (§2023:14.9.32.4 GR2), so the count is the number of RELEASE statements executed and
      *> nothing else reaches the sort (kb/Work PB347).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB347RI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRTF ASSIGN TO "pb347ri.tmp".
           SELECT OUTF ASSIGN TO "pb347ri.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       SD  SRTF.
       01  SRT-REC.
           05  SR-KEY   PIC X(3).
           05  SR-DATA  PIC X(5).
       FD  OUTF.
       01  OUT-REC.
           05  OR-KEY   PIC X(3).
           05  OR-DATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       01  WS-N    PIC 9(3) VALUE 0.
       01  WS-ST   PIC X(2).
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SRTF ASCENDING KEY SR-KEY
                INPUT PROCEDURE IS IN-PROC
                OUTPUT PROCEDURE IS OUT-PROC.
           MOVE WS-N TO WS-N-E
           DISPLAY "N=" WS-N-E.
           PERFORM FD-PARA.
           EXIT PROGRAM.
       IN-PROC.
           MOVE "CCC" TO SR-KEY.
           MOVE "ccccc" TO SR-DATA.
           RELEASE SRT-REC.
           MOVE "AAA" TO SR-KEY.
           MOVE "aaaaa" TO SR-DATA.
           RELEASE SRT-REC OF SRTF.
           MOVE "BBB" TO SR-KEY.
           MOVE "bbbbb" TO SR-DATA.
           RELEASE SRT-REC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SRTF
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "R=[" SRT-REC "]"
                              ADD 1 TO WS-N
               END-RETURN
           END-PERFORM.
       FD-PARA.
           OPEN OUTPUT OUTF.
           MOVE "111" TO OR-KEY.
           MOVE "aaaaa" TO OR-DATA.
           WRITE OUT-REC.
           MOVE "222" TO OR-KEY.
           MOVE "bbbbb" TO OR-DATA.
           WRITE OUT-REC OF OUTF.
           CLOSE OUTF.
           OPEN I-O OUTF.
           READ OUTF AT END CONTINUE END-READ.
           MOVE "999" TO OR-KEY.
           REWRITE OUT-REC OF OUTF.
           DISPLAY "RWST=" WS-ST.
           CLOSE OUTF.
           OPEN INPUT OUTF.
           READ OUTF AT END CONTINUE END-READ.
           DISPLAY "F1=[" OUT-REC "]".
           READ OUTF AT END CONTINUE END-READ.
           DISPLAY "F2=[" OUT-REC "]".
           CLOSE OUTF.
       END PROGRAM PB347RI.
      *>--- test
      *> id: pb347_record_name_identity_85
      *> rules: [SR-14.9.32.3-1, SR-14.9.51.3-5, FMT-14.9.32.2]
      *> accept: [85, 2002]
      *>---
      *> ISO 1989:2023 §2023:14.9.32.3 SR1 / §2023:14.9.51.3 SR5 at the OLDEST supported edition. The rules are
      *> written identically in ANSI X3.23-1985, so there is no edition gate: a qualified record-name-1
      *> binds at --std 85 exactly as at 2023, and the SD returns exactly the records RELEASE named
      *> (§2023:14.9.32.4 GR2). This is the acceptance twin of the pb347-* negative corpus (kb/Work PB347).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB347R8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRTF ASSIGN TO "pb347r8.tmp".
           SELECT OUTF ASSIGN TO "pb347r8.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD  SRTF.
       01  SRT-REC.
           05  SR-KEY   PIC X(3).
           05  SR-DATA  PIC X(5).
       FD  OUTF.
       01  OUT-REC.
           05  OR-KEY   PIC X(3).
           05  OR-DATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       01  WS-N    PIC 9(3) VALUE 0.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SRTF ASCENDING KEY SR-KEY
                INPUT PROCEDURE IS IN-PROC
                OUTPUT PROCEDURE IS OUT-PROC.
           MOVE WS-N TO WS-N-E
           DISPLAY "N=" WS-N-E.
           PERFORM FD-PARA.
           EXIT PROGRAM.
       IN-PROC.
           MOVE "BBB" TO SR-KEY.
           MOVE "bbbbb" TO SR-DATA.
           RELEASE SRT-REC OF SRTF.
           MOVE "AAA" TO SR-KEY.
           MOVE "aaaaa" TO SR-DATA.
           RELEASE SRT-REC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SRTF
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "R=[" SRT-REC "]"
                              ADD 1 TO WS-N
               END-RETURN
           END-PERFORM.
       FD-PARA.
           OPEN OUTPUT OUTF.
           MOVE "111" TO OR-KEY.
           MOVE "zzzzz" TO OR-DATA.
           WRITE OUT-REC OF OUTF.
           CLOSE OUTF.
           OPEN INPUT OUTF.
           READ OUTF AT END CONTINUE END-READ.
           DISPLAY "F1=[" OUT-REC "]".
           CLOSE OUTF.
       END PROGRAM PB347R8.
      *>--- test
      *> id: pb348_from_into_move_rules_85
      *> rules: [SR-14.9.32.3-3, GR-14.9.32.4-4, GR-14.9.34.4-5]
      *> accept: [85]
      *>---
      *> ISO 1989:2023 14.9.32.4 GR4 a), 14.9.51.4 GR5 a), 14.9.35.4 GR7 a) -- each makes a ... FROM
      *> phrase EXACTLY "MOVE identifier-1 TO record-name-1 according to the rules specified for the
      *> MOVE statement", followed by the same statement without the phrase; 14.9.30.4 GR4 b) and
      *> 14.9.34.4 GR5 b) make ... INTO exactly the reverse move, "according to the rules for the
      *> MOVE statement without the CORRESPONDING phrase".  This program writes each phrase beside the
      *> explicit statement pair it is equivalent to, so the equivalence is what is measured.
      *> DERIVATION -- every expected line follows from the rules above, nothing from the compiler.
      *>  . INTO1 / INTO2: the two records were placed by `WRITE F-REC FROM WS-SEND` and by the
      *>    explicit `MOVE WS-SEND2 TO F-REC` + `WRITE F-REC`.  GR5 a) makes the first pair identical
      *>    to the second, so the file holds WS-SEND then WS-SEND2 in that order, and 14.9.30.4
      *>    GR4 b) hands each back unchanged: BBBbbbbb then AAAaaaaa.
      *>  . RWFROM: `REWRITE F-REC FROM WS-RW` is 14.9.35.4 GR7 a)'s MOVE followed by the REWRITE, and
      *>    14.9.35.4 GR2 replaces the record last read -- the first -- so re-reading the first record
      *>    yields WS-RW: RRRrrrrr.
      *>  . RET lines: `RELEASE SRT-REC FROM WS-SEND` (GR4 a)) and the explicit MOVE+RELEASE pair put
      *>    BBBbbbbb and AAAaaaaa into the sort file, and 14.9.40.4 GR8 a) returns the lower key
      *>    first, so ASCENDING SRT-REC gives AAAaaaaa then BBBbbbbb -- read out through
      *>    `RETURN ... INTO`, 14.9.34.4 GR5 b).
      *> The whole receiving area is displayed inside [ ] so a trailing-blank difference cannot be
      *> trimmed away by the corpus runner's per-line trailing-space normalisation.
      *> kb/Work PB348: every one of these five phrases used to build its implicit MOVE in the
      *> EMITTER, downstream of the bind-time MOVE screens and of the storage facts codegen consumes.
      *> The 85 leg.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB348P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb348p1f.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SRTF ASSIGN TO "pb348p1s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(8).
       SD SRTF.
       01 SRT-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-SEND PIC X(8) VALUE "BBBbbbbb".
       01 WS-SEND2 PIC X(8) VALUE "AAAaaaaa".
       01 WS-RW   PIC X(8) VALUE "RRRrrrrr".
       01 WS-RECV PIC X(8).
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           WRITE F-REC FROM WS-SEND
           MOVE WS-SEND2 TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           READ F INTO WS-RECV AT END CONTINUE END-READ
           DISPLAY "INTO1=[" WS-RECV "]"
           READ F INTO WS-RECV AT END CONTINUE END-READ
           DISPLAY "INTO2=[" WS-RECV "]"
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           REWRITE F-REC FROM WS-RW
           CLOSE F
           OPEN INPUT F
           READ F INTO WS-RECV AT END CONTINUE END-READ
           DISPLAY "RWFROM=[" WS-RECV "]"
           CLOSE F
           SORT SRTF ON ASCENDING KEY SRT-REC
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           DISPLAY "DONE"
           EXIT PROGRAM.
       FEED.
           RELEASE SRT-REC FROM WS-SEND
           MOVE WS-SEND2 TO SRT-REC
           RELEASE SRT-REC.
       DRAIN.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SRTF RECORD INTO WS-RECV
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "RET=[" WS-RECV "]"
               END-RETURN
           END-PERFORM.
       END PROGRAM PB348P1.
      *>--- test
      *> id: pb348_from_into_move_rules_2023
      *> rules: [SR-14.9.32.3-3, GR-14.9.32.4-4, GR-14.9.34.4-5, GR-14.9.35.4-2, GR-14.9.35.4-7, GR-14.9.51.4-5]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO 1989:2023 14.9.32.4 GR4 a), 14.9.51.4 GR5 a), 14.9.35.4 GR7 a) -- each makes a ... FROM
      *> phrase EXACTLY "MOVE identifier-1 TO record-name-1 according to the rules specified for the
      *> MOVE statement", followed by the same statement without the phrase; 14.9.30.4 GR4 b) and
      *> 14.9.34.4 GR5 b) make ... INTO exactly the reverse move, "according to the rules for the
      *> MOVE statement without the CORRESPONDING phrase".  This program writes each phrase beside the
      *> explicit statement pair it is equivalent to, so the equivalence is what is measured.
      *> DERIVATION -- every expected line follows from the rules above, nothing from the compiler.
      *>  . INTO1 / INTO2: the two records were placed by `WRITE F-REC FROM WS-SEND` and by the
      *>    explicit `MOVE WS-SEND2 TO F-REC` + `WRITE F-REC`.  GR5 a) makes the first pair identical
      *>    to the second, so the file holds WS-SEND then WS-SEND2 in that order, and 14.9.30.4
      *>    GR4 b) hands each back unchanged: BBBbbbbb then AAAaaaaa.
      *>  . RWFROM: `REWRITE F-REC FROM WS-RW` is 14.9.35.4 GR7 a)'s MOVE followed by the REWRITE, and
      *>    14.9.35.4 GR2 replaces the record last read -- the first -- so re-reading the first record
      *>    yields WS-RW: RRRrrrrr.
      *>  . RET lines: `RELEASE SRT-REC FROM WS-SEND` (GR4 a)) and the explicit MOVE+RELEASE pair put
      *>    BBBbbbbb and AAAaaaaa into the sort file, and 14.9.40.4 GR8 a) returns the lower key
      *>    first, so ASCENDING SRT-REC gives AAAaaaaa then BBBbbbbb -- read out through
      *>    `RETURN ... INTO`, 14.9.34.4 GR5 b).
      *> The whole receiving area is displayed inside [ ] so a trailing-blank difference cannot be
      *> trimmed away by the corpus runner's per-line trailing-space normalisation.
      *> kb/Work PB348: every one of these five phrases used to build its implicit MOVE in the
      *> EMITTER, downstream of the bind-time MOVE screens and of the storage facts codegen consumes.
      *> The 2023 leg.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB348P4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb348p4f.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SRTF ASSIGN TO "pb348p4s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(8).
       SD SRTF.
       01 SRT-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-SEND PIC X(8) VALUE "BBBbbbbb".
       01 WS-SEND2 PIC X(8) VALUE "AAAaaaaa".
       01 WS-RW   PIC X(8) VALUE "RRRrrrrr".
       01 WS-RECV PIC X(8).
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           WRITE F-REC FROM WS-SEND
           MOVE WS-SEND2 TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           READ F INTO WS-RECV AT END CONTINUE END-READ
           DISPLAY "INTO1=[" WS-RECV "]"
           READ F INTO WS-RECV AT END CONTINUE END-READ
           DISPLAY "INTO2=[" WS-RECV "]"
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           REWRITE F-REC FROM WS-RW
           CLOSE F
           OPEN INPUT F
           READ F INTO WS-RECV AT END CONTINUE END-READ
           DISPLAY "RWFROM=[" WS-RECV "]"
           CLOSE F
           SORT SRTF ON ASCENDING KEY SRT-REC
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           DISPLAY "DONE"
           EXIT PROGRAM.
       FEED.
           RELEASE SRT-REC FROM WS-SEND
           MOVE WS-SEND2 TO SRT-REC
           RELEASE SRT-REC.
       DRAIN.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SRTF RECORD INTO WS-RECV
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "RET=[" WS-RECV "]"
               END-RETURN
           END-PERFORM.
       END PROGRAM PB348P4.
