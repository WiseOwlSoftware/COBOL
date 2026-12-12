      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-seg-sort-procs-one-independent-85
      *> rules: [1985-GR-XI.4.4.4-14]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:XVI.3.3.4 (cite.py: OK): "If a SORT statement appears in a section that is not an independent segment"
      *> A SORT in the fixed portion whose input and output procedures lie wholly in one independent
      *> segment (50) is legal and runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGSRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K PIC 9.
       WORKING-STORAGE SECTION.
       01  K-E PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ON ASCENDING KEY K
               INPUT PROCEDURE IS INP
               OUTPUT PROCEDURE IS OUTP.
           DISPLAY "DONE".
           EXIT PROGRAM.
       INP SECTION 50.
       IN1.
           MOVE 3 TO K.
           RELEASE SR.
           MOVE 1 TO K.
           RELEASE SR.
           MOVE 2 TO K.
           RELEASE SR.
       OUTP SECTION 50.
       OU1.
           RETURN SW AT END GO TO OU9.
           MOVE K TO K-E
           DISPLAY "K " K-E.
           GO TO OU1.
       OU9.
           EXIT.
       END PROGRAM SEGSRT.
      *>--- test
      *> id: pb5924-seg-sort-procs-two-independent-85
      *> rules: [1985-GR-XI.4.4.4-14]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:XVI.3.3.4 (cite.py: OK): "If a SORT statement appears in a section that is not an independent segment"
      *> A SORT in the fixed portion whose input procedure spans independent segments 50 and 60: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGSRB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K PIC 9.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ON ASCENDING KEY K
               INPUT PROCEDURE IS INA THRU INB
               OUTPUT PROCEDURE IS OUTP.
           STOP RUN.
       INA SECTION 50.
       IA1.
           MOVE 3 TO K.
           RELEASE SR.
       INB SECTION 60.
       IB1.
           MOVE 1 TO K.
           RELEASE SR.
       OUTP SECTION.
       OU1.
           RETURN SW AT END GO TO OU9.
           DISPLAY "K " K.
           GO TO OU1.
       OU9.
           EXIT.
      *>--- test
      *> id: g85_f27_04
      *> rules: [1985-GR-XI.4.4.4-2]
      *> accept: [85]
      *>---
      *> §1985:XI.4.4.4 GR2 - KEY data-names in decreasing significance
      *> left to right "without regard to how they are divided into KEY
      *> phrases"; GR2a ASCENDING lowest to highest, GR2b DESCENDING
      *> highest to lowest, by the relation-condition comparison (K2 is
      *> a signed numeric key, compared algebraically: -05 < 00 < 03).
      *> The same six records (K1, K2, ID) are sorted five ways and the
      *> IDs printed in return order. S1 (one KEY phrase, K1 K2) and S2
      *> (two KEY phrases) must agree (GR2's "without regard"); S3 mixes
      *> directions (GR2a and GR2b); S4 makes K2 the major key by
      *> listing it first (the leftmost data-name is the major key); S5
      *> is DESCENDING on both. Every K1/K2 pair is distinct, so GR4's
      *> undefined tie order is never consulted.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2704.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "g85f2704s.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SF-REC.
           05  K1        PIC X.
           05  K2        PIC S99.
           05  ID-X      PIC X.
       WORKING-STORAGE SECTION.
       01  INIT-DATA.
           05  FILLER    PIC X(4) VALUE "B031".
           05  FILLER    PIC X(4) VALUE "A052".
           05  FILLER    PIC X(4) VALUE "B053".
           05  FILLER    PIC X(4) VALUE "A034".
           05  FILLER    PIC X(4) VALUE "B005".
           05  FILLER    PIC X(4) VALUE "A006".
       01  INIT-TAB REDEFINES INIT-DATA.
           05  INIT-ENT  OCCURS 6 TIMES.
               10  I-K1  PIC X.
               10  I-K2  PIC 99.
               10  I-ID  PIC X.
       01  SIGNS         PIC X(6) VALUE "+--+++".
       01  SIGN-TAB REDEFINES SIGNS.
           05  I-SIGN    PIC X OCCURS 6 TIMES.
       01  IX            PIC 9.
       01  OX            PIC 9.
       01  EOF-SW        PIC X.
       01  RESULT        PIC X(6).
       01  RES-TAB REDEFINES RESULT.
           05  R-ID      PIC X OCCURS 6 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SF ON ASCENDING KEY K1 K2
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "S1 " RESULT.
           SORT SF ON ASCENDING KEY K1 ON ASCENDING KEY K2
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "S2 " RESULT.
           SORT SF ON ASCENDING KEY K1 ON DESCENDING KEY K2
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "S3 " RESULT.
           SORT SF ON DESCENDING KEY K2 ON ASCENDING KEY K1
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "S4 " RESULT.
           SORT SF ON DESCENDING KEY K1 K2
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "S5 " RESULT.
           EXIT PROGRAM.
       IN-P.
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 6
               MOVE I-K1 (IX) TO K1
               IF I-SIGN (IX) = "-"
                   COMPUTE K2 = 0 - I-K2 (IX)
               ELSE
                   MOVE I-K2 (IX) TO K2
               END-IF
               MOVE I-ID (IX) TO ID-X
               RELEASE SF-REC
           END-PERFORM.
       OUT-P.
           MOVE SPACES TO RESULT.
           MOVE 0 TO OX.
           MOVE "N" TO EOF-SW.
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SF
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END
                       ADD 1 TO OX
                       MOVE ID-X TO R-ID (OX)
               END-RETURN
           END-PERFORM.
       END PROGRAM G85F2704.
      *>--- test
      *> id: w85_pb704_sort_duplicates_in_order_85
      *> rules: [1985-GR-XI.4.4.4-3]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   pb704_sort_duplicates_in_order_85, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1985:XI.4.4.4 GR3 "If the DUPLICATES phrase is
      *>     specified and the contents of all the key data"
      *> kb/Work PB704 - `SORT ... WITH DUPLICATES IN ORDER` (ISO 14.9.40.2). ORDER is the phrase's own
      *> word, not a name: it rode `cobolWord`, and the 8.9 funnel - which screens every IDENTIFIER
      *> occurrence POSITION-BLIND - answered `'ORDER' is a reserved word ... and cannot be used as a
      *> user-defined word` at every edition from 2002 (8.9 reserves ORDER since 2002). The phrase is the
      *> ONLY way a program can demand 14.9.40.4 GR3's defined order for records equal on every key, so the
      *> workaround was a program whose result GR4 leaves UNDEFINED. ORDER is now a lexer token with a
      *> cobol-words.json nameSlot row (the FORMAT precedent), so the phrase parses at every edition and
      *> `01 ORDER PIC X.` still draws COBOL0901 at 2002+.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>   14.9.40.4 GR8 a) - ASCENDING, so the record with the LOWER key is returned first: every A
      *>                      before every B.
      *>   14.9.40.4 GR3 b) - among records whose key data items are all equal, the order of return is
      *>                      "the order in which these records are released by an input procedure".
      *>                      IN-PROC releases B1 A1 B2 A2 B3 A3, so the A group returns A1 A2 A3 and the
      *>                      B group B1 B2 B3.
      *> Hence OUT=A1 A2 A3 B1 B2 B3, then DONE. Without the DUPLICATES phrase GR4 makes that order
      *> undefined, which is exactly what this phrase buys and what the rejection took away.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB704DUP8585.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S-FILE ASSIGN TO "pb704dup85.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  S-FILE.
       01  S-REC.
           05  S-KEY PIC X.
           05  S-TAG PIC X.
       WORKING-STORAGE SECTION.
       01  W-I   PIC 9 VALUE 0.
       01  W-EOF PIC X VALUE "N".
       01  W-SRC.
           05  FILLER PIC XX VALUE "B1".
           05  FILLER PIC XX VALUE "A1".
           05  FILLER PIC XX VALUE "B2".
           05  FILLER PIC XX VALUE "A2".
           05  FILLER PIC XX VALUE "B3".
           05  FILLER PIC XX VALUE "A3".
       01  W-SRC-R REDEFINES W-SRC.
           05  W-PAIR PIC XX OCCURS 6 TIMES.
       PROCEDURE DIVISION.
       MAIN-SECT SECTION.
       MAIN.
           SORT S-FILE ON ASCENDING KEY S-KEY
               WITH DUPLICATES IN ORDER
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "DONE".
           EXIT PROGRAM.
       IN-PROC SECTION.
       IN-P.
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 6
               MOVE W-PAIR (W-I) TO S-REC
               RELEASE S-REC
           END-PERFORM.
       OUT-PROC SECTION.
       OUT-P.
           PERFORM UNTIL W-EOF = "Y"
               RETURN S-FILE AT END MOVE "Y" TO W-EOF
                   NOT AT END DISPLAY "OUT=" S-REC
               END-RETURN
           END-PERFORM.
       END PROGRAM PB704DUP8585.
      *>--- test
      *> id: g85_bf07_03
      *> rules: [1985-GR-XI.4.4.4-5]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:XI.4.4.4 GR5 - "The collating sequence that applies to the
      *> comparison of the nonnumeric key data items specified is
      *> determined at the beginning of the execution of the SORT
      *> statement in the following order of precedence: a. First, the
      *> collating sequence established by the COLLATING SEQUENCE
      *> phrase, if specified, in the SORT statement. b. Second, the
      *> collating sequence established as the program collating
      *> sequence."
      *> Program sequence REVSEQ = "C" "B" "A" "2" "1" (§1985:VI.4.4.4
      *> GR5): C < B < A < 2 < 1, every other character after them in
      *> native order (§1985:VI.4.5.4 GR4d). ALT = "B" "C" "A".
      *> T1 - GR5b, no phrase: keys A B C under REVSEQ return CBA
      *>   (native order would give ABC).
      *> T2 - GR5a, COLLATING SEQUENCE IS ALT: B < C < A, so BCA (the
      *>   program sequence would give CBA).
      *> T3 - the rule's word "nonnumeric": a numeric key takes no
      *>   collating sequence; it is ordered "according to the rules
      *>   for comparison of operands in a relation condition"
      *>   (§1985:XI.4.4.4 GR2a), i.e. by algebraic value: 2 1 3 return
      *>   123. Weighed as characters under REVSEQ they would give 213.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0703.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE IS REVSEQ.
       SPECIAL-NAMES.
           ALPHABET REVSEQ IS "C" "B" "A" "2" "1"
           ALPHABET ALT IS "B" "C" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "BF0703WK".
           SELECT NFILE ASSIGN TO "BF0703NK".
       DATA DIVISION.
       FILE SECTION.
       SD  SFILE.
       01  SREC.
           05  SKEY PIC X.
       SD  NFILE.
       01  NREC.
           05  NKEY PIC 9.
       WORKING-STORAGE SECTION.
       01  RESULT-LINE PIC X(3) VALUE SPACES.
       01  IX PIC 9 VALUE 0.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SORT SFILE ON ASCENDING KEY SKEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "T1=" RESULT-LINE.
           SORT SFILE ON ASCENDING KEY SKEY
               COLLATING SEQUENCE IS ALT
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "T2=" RESULT-LINE.
           SORT NFILE ON ASCENDING KEY NKEY
               INPUT PROCEDURE IS N-IN-PROC
               OUTPUT PROCEDURE IS N-OUT-PROC.
           DISPLAY "T3=" RESULT-LINE.
           EXIT PROGRAM.
       IN-PROC SECTION.
       IN-PARA.
           MOVE "A" TO SKEY.
           RELEASE SREC.
           MOVE "B" TO SKEY.
           RELEASE SREC.
           MOVE "C" TO SKEY.
           RELEASE SREC.
       OUT-PROC SECTION.
       OUT-PARA.
           MOVE SPACES TO RESULT-LINE.
           MOVE 0 TO IX.
           MOVE "N" TO EOF-FLAG.
           PERFORM RET-PARA UNTIL EOF-FLAG = "Y".
           GO TO OUT-EXIT.
       RET-PARA.
           RETURN SFILE AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N"
               ADD 1 TO IX
               MOVE SKEY TO RESULT-LINE (IX:1).
       OUT-EXIT.
           EXIT.
       N-IN-PROC SECTION.
       N-IN-PARA.
           MOVE 2 TO NKEY.
           RELEASE NREC.
           MOVE 1 TO NKEY.
           RELEASE NREC.
           MOVE 3 TO NKEY.
           RELEASE NREC.
       N-OUT-PROC SECTION.
       N-OUT-PARA.
           MOVE SPACES TO RESULT-LINE.
           MOVE 0 TO IX.
           MOVE "N" TO EOF-FLAG.
           PERFORM N-RET-PARA UNTIL EOF-FLAG = "Y".
           GO TO N-OUT-EXIT.
       N-RET-PARA.
           RETURN NFILE AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N"
               ADD 1 TO IX
               MOVE NKEY TO RESULT-LINE (IX:1).
       N-OUT-EXIT.
           EXIT.
       END PROGRAM G85BF0703.
      *>--- test
      *> id: w85_1985-GR-XI_4_4_4-5a
      *> rules: [1985-GR-XI.4.4.4-5]
      *> accept: [85]
      *>---
      *> §1985:XI.4.4.4 GR5 (THE SORT STATEMENT): "The
      *>   collating sequence that applies to the comparison
      *>   of the nonnumeric key data items specified is
      *>   determined at the beginning of the execution of the
      *>   SORT statement in the following order of
      *>   precedence:" a. "First, the collating sequence
      *>   established by the COLLATING SEQUENCE phrase, if
      *>   specified, in the SORT statement." b. "Second, the
      *>   collating sequence established as the program
      *>   collating sequence."
      *> The only sequence a portable program can fix for
      *>   every character is STANDARD-1 or STANDARD-2
      *>   (§1985:VI.4.5.4 GR4a: "the character code set or
      *>   collating sequence identified is that defined in
      *>   American National Standard X3.4-1977"): the 7-bit
      *>   code, whose ascending order is digits, then upper
      *>   case, then lower case. The native sequence of an
      *>   EBCDIC machine orders them lower case, upper case,
      *>   digits, so a SORT that read the native sequence
      *>   would return a different order.
      *> This test, GR5b: no COLLATING SEQUENCE phrase, so the
      *>   program collating sequence (STANDARD-1, named in
      *>   the OBJECT-COMPUTER paragraph) applies. Keys
      *>   released b 1 A a 0 B ascend (§1985:XI.4.4.4 GR2a:
      *>   "When the ASCENDING phrase is specified, the sorted
      *>   sequence will be from the lowest value") by the
      *>   code values 0 < 1 < A < B < a < b: 01ABab. It fails
      *>   when the sequence the SORT reads is the native one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SRT5A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "w85srt5a.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SFILE.
       01  SREC.
           05  SKEY PIC X.
       WORKING-STORAGE SECTION.
       01  RESULT-LINE PIC X(6) VALUE SPACES.
       01  IX PIC 9 VALUE 0.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SORT SFILE ON ASCENDING KEY SKEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "T=" RESULT-LINE.
           EXIT PROGRAM.
       IN-PROC SECTION.
       IN-PARA.
           MOVE "b" TO SKEY.
           RELEASE SREC.
           MOVE "1" TO SKEY.
           RELEASE SREC.
           MOVE "A" TO SKEY.
           RELEASE SREC.
           MOVE "a" TO SKEY.
           RELEASE SREC.
           MOVE "0" TO SKEY.
           RELEASE SREC.
           MOVE "B" TO SKEY.
           RELEASE SREC.
       OUT-PROC SECTION.
       OUT-PARA.
           MOVE SPACES TO RESULT-LINE.
           MOVE 0 TO IX.
           MOVE "N" TO EOF-FLAG.
           PERFORM RET-PARA UNTIL EOF-FLAG = "Y".
           GO TO OUT-EXIT.
       RET-PARA.
           RETURN SFILE AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N"
               ADD 1 TO IX
               MOVE SKEY TO RESULT-LINE (IX:1).
       OUT-EXIT.
           EXIT.
       END PROGRAM W85SRT5A.
      *>--- test
      *> id: w85_1985-GR-XI_4_4_4-5b
      *> rules: [1985-GR-XI.4.4.4-5]
      *> accept: [85]
      *>---
      *> §1985:XI.4.4.4 GR5 (THE SORT STATEMENT): "The
      *>   collating sequence that applies to the comparison
      *>   of the nonnumeric key data items specified is
      *>   determined at the beginning of the execution of the
      *>   SORT statement in the following order of
      *>   precedence:" a. "First, the collating sequence
      *>   established by the COLLATING SEQUENCE phrase, if
      *>   specified, in the SORT statement." b. "Second, the
      *>   collating sequence established as the program
      *>   collating sequence."
      *> The only sequence a portable program can fix for
      *>   every character is STANDARD-1 or STANDARD-2
      *>   (§1985:VI.4.5.4 GR4a: "the character code set or
      *>   collating sequence identified is that defined in
      *>   American National Standard X3.4-1977"): the 7-bit
      *>   code, whose ascending order is digits, then upper
      *>   case, then lower case. The native sequence of an
      *>   EBCDIC machine orders them lower case, upper case,
      *>   digits, so a SORT that read the native sequence
      *>   would return a different order.
      *> This test, GR5a: the program collating sequence is
      *>   the literal alphabet LITSEQ, a < B < 1
      *>   (§1985:VI.4.5.4 GR4d: "The order in which the
      *>   literals appear in the ALPHABET clause specifies,
      *>   in ascending sequence, the ordinal number of the
      *>   character within the collating sequence being
      *>   specified."), but the SORT names the STANDARD-1
      *>   alphabet in its COLLATING SEQUENCE phrase, which
      *>   takes precedence (GR5a over GR5b). Keys 1 B a
      *>   ascend by the code values 1 < B < a: 1Ba. Were the
      *>   program collating sequence applied the result would
      *>   be aB1, and the test fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SRT5B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS LITSEQ.
       SPECIAL-NAMES.
           ALPHABET LITSEQ IS "a" "B" "1"
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "w85srt5b.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SFILE.
       01  SREC.
           05  SKEY PIC X.
       WORKING-STORAGE SECTION.
       01  RESULT-LINE PIC X(6) VALUE SPACES.
       01  IX PIC 9 VALUE 0.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SORT SFILE ON ASCENDING KEY SKEY
               COLLATING SEQUENCE IS ISO-SEQ
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "T=" RESULT-LINE.
           EXIT PROGRAM.
       IN-PROC SECTION.
       IN-PARA.
           MOVE "1" TO SKEY.
           RELEASE SREC.
           MOVE "B" TO SKEY.
           RELEASE SREC.
           MOVE "a" TO SKEY.
           RELEASE SREC.
       OUT-PROC SECTION.
       OUT-PARA.
           MOVE SPACES TO RESULT-LINE.
           MOVE 0 TO IX.
           MOVE "N" TO EOF-FLAG.
           PERFORM RET-PARA UNTIL EOF-FLAG = "Y".
           GO TO OUT-EXIT.
       RET-PARA.
           RETURN SFILE AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N"
               ADD 1 TO IX
               MOVE SKEY TO RESULT-LINE (IX:1).
       OUT-EXIT.
           EXIT.
       END PROGRAM W85SRT5B.
      *>--- test
      *> id: 1985-GR-XI_4_4_4-6
      *> rules: [1985-GR-XI.4.4.4-6]
      *> accept: [85]
      *>---
      *> §1985:XI.4.4.4 GR6 (THE SORT STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTPH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO INFILE.
           SELECT OUT-FILE ASSIGN TO OUTFILE.
           SELECT SRT-FILE ASSIGN TO SRTWORK.
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE
           LABEL RECORDS ARE STANDARD.
       01  IN-REC PIC X(3).
       FD  OUT-FILE
           LABEL RECORDS ARE STANDARD.
       01  OUT-REC PIC X(3).
       SD  SRT-FILE.
       01  SRT-REC.
           05 SRT-KEY PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN-FILE.
           MOVE "CCC" TO IN-REC.
           WRITE IN-REC.
           MOVE "AAA" TO IN-REC.
           WRITE IN-REC.
           MOVE "BBB" TO IN-REC.
           WRITE IN-REC.
           CLOSE IN-FILE.
           SORT SRT-FILE ON ASCENDING KEY SRT-KEY
               USING IN-FILE GIVING OUT-FILE.
           OPEN INPUT OUT-FILE.
           READ OUT-FILE AT END MOVE "EOF" TO OUT-REC.
           DISPLAY OUT-REC.
           READ OUT-FILE AT END MOVE "EOF" TO OUT-REC.
           DISPLAY OUT-REC.
           READ OUT-FILE AT END MOVE "EOF" TO OUT-REC.
           DISPLAY OUT-REC.
           CLOSE OUT-FILE.
           OPEN INPUT IN-FILE.
           CLOSE IN-FILE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM SRTPH.
