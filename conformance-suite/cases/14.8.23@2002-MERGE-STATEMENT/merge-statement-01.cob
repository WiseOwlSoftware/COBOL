      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2mrg-format-arms
      *> rules: [2002-FMT-14.8.23.1, 2002-SR-14.8.23.2-4, 2002-FMT-14.8.32.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.23.1 (general format) - the MERGE arms written
      *>   here: ON and KEY written and omitted, two KEY phrases and
      *>   one KEY phrase naming two keys, COLLATING SEQUENCE omitted,
      *>   "IS alphabet-name-1" alone (L5), "IS alphabet-name-1
      *>   alphabet-name-2" (COLLATING omitted, L2), "FOR ALPHANUMERIC
      *>   IS" alone (L3), "FOR NATIONAL IS" alone (L6) and both
      *>   choice-indicator alternatives with NATIONAL first (L4;
      *>   §2002:5.1.5.3 "The alternatives may be specified in any
      *>   order."), USING two files, GIVING one and two files, OUTPUT
      *>   PROCEDURE with THROUGH and with THRU (§2002:14.8.23.2 SR8).
      *>   (OUTPUT PROCEDURE without THRU:
      *>   g2mrg01-merge-anywhere-but-declaratives.)
      *> §2002:14.8.23.2 SR4b "Key data-names may be qualified." (SW-K1
      *>   OF SW-R) and SR4e: SW has a second record SW-R2 that does not
      *>   describe the keys ("need be described in only one of the
      *>   record descriptions").
      *> §2002:14.8.32.1 (RETURN format): RECORD INTO ... AT END ... NOT
      *>   AT END ... END-RETURN, and RECORD AT END ending at a period.
      *> DERIVATION (2002 text only). REV is ALPHABET "C" "B" "A", so
      *>   C < B < A (§2002:12.2.6.3 GR7k). Keys are listed in order of
      *>   decreasing significance (§2002:14.8.23.3 GR3), ASCENDING is
      *>   lowest first and DESCENDING highest first (GR3a, GR3b), the
      *>   COLLATING SEQUENCE alphabet applies to alphanumeric keys
      *>   (GR5a), and equal keys come back in USING order, file by
      *>   file (GR4a, GR4b). Every input file is in key order (GR6).
      *>   L1 SQ1 = A9x1 A1x1 C5x1, SQ2 = A5y2 B7y2 C8y2, K1 ascending
      *>     then K2 descending, native order: A9x1 A5y2 A1x1 B7y2
      *>     C8y2 C5x1, written to each GIVING file (GR12).
      *>   L3 same inputs, K1 descending under REV (A highest): the A
      *>     records SQ1 first (A9x1 A1x1 A5y2), B7y2, then the C
      *>     records SQ1 first (C5x1 C8y2); RETURN INTO delivers each
      *>     (§2002:14.8.32.3 GR4), the at end condition ends the loop
      *>     (GR3), and the THROUGH range runs on into OP-B.
      *>   L2 SQ1 = C1c5 A1a5, SQ2 = B1b6, K1 K2 ascending under REV:
      *>     C1c5 B1b6 A1a5 (native order would put A1a5 first).
      *>   L5 same inputs, K1 ascending under "IS REV" alone, which
      *>     names the alphanumeric sequence (GR5a): C1c5 B1b6 A1a5.
      *>   L4 same inputs and REV through the two-alternative form:
      *>     C1c5 B1b6 A1a5, gathered by the period-ended RETURN.
      *>   L6 SQ1 = A1a5 C1c5, SQ2 = B1b6, K1 ascending under "FOR
      *>     NATIONAL IS ALN" alone. That phrase sets only the national
      *>     sequence; the keys are alphanumeric, so the program
      *>     collating sequence (native: no PROGRAM COLLATING SEQUENCE
      *>     clause) applies (GR5, GR5b "Second, the collating
      *>     sequences established as the program collating
      *>     sequences."): A1a5 B1b6 C1c5.
      *> A compiler that drops the alphabet, the second key, a GIVING
      *>   file, the tie order or the THRU range, or refuses a form,
      *>   fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MRGFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "C" "B" "A"
           ALPHABET ALN FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ1 ASSIGN TO "g2mrgfm1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SQ2 ASSIGN TO "g2mrgfm2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SQ3 ASSIGN TO "g2mrgfm3.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SQ4 ASSIGN TO "g2mrgfm4.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "g2mrgfm.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD SQ1.
       01 SQ1-R PIC X(4).
       FD SQ2.
       01 SQ2-R PIC X(4).
       FD SQ3.
       01 SQ3-R PIC X(4).
       FD SQ4.
       01 SQ4-R PIC X(4).
       SD SW.
       01 SW-R.
          05 SW-K1 PIC X.
          05 SW-K2 PIC X.
          05 SW-D  PIC XX.
       01 SW-R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 W   PIC X(4).
       01 EOF PIC 9 VALUE 0.
       01 ACC PIC X(40).
       01 P   PIC 99.
       PROCEDURE DIVISION.
       M-0.
           OPEN OUTPUT SQ1 SQ2
           WRITE SQ1-R FROM "A9x1"
           WRITE SQ1-R FROM "A1x1"
           WRITE SQ1-R FROM "C5x1"
           WRITE SQ2-R FROM "A5y2"
           WRITE SQ2-R FROM "B7y2"
           WRITE SQ2-R FROM "C8y2"
           CLOSE SQ1 SQ2
      *> L1: two KEY phrases (ON and the second KEY omitted), a
      *>     qualified key, no COLLATING SEQUENCE, GIVING two files.
           MERGE SW ON ASCENDING KEY SW-K1 OF SW-R DESCENDING SW-K2
               USING SQ1 SQ2
               GIVING SQ3 SQ4
           MOVE SPACES TO ACC MOVE 1 TO P MOVE 0 TO EOF
           OPEN INPUT SQ3
           PERFORM UNTIL EOF = 1
               READ SQ3 AT END MOVE 1 TO EOF
                   NOT AT END STRING " " SQ3-R DELIMITED BY SIZE
                                  INTO ACC WITH POINTER P
               END-READ
           END-PERFORM
           CLOSE SQ3
           DISPLAY "L1 SQ3" ACC(1:P - 1)
           MOVE SPACES TO ACC MOVE 1 TO P MOVE 0 TO EOF
           OPEN INPUT SQ4
           PERFORM UNTIL EOF = 1
               READ SQ4 AT END MOVE 1 TO EOF
                   NOT AT END STRING " " SQ4-R DELIMITED BY SIZE
                                  INTO ACC WITH POINTER P
               END-READ
           END-PERFORM
           CLOSE SQ4
           DISPLAY "L1 SQ4" ACC(1:P - 1)
      *> L3: DESCENDING under FOR ALPHANUMERIC IS REV, an output
      *>     procedure range written with THROUGH.
           MOVE SPACES TO ACC MOVE 1 TO P MOVE 0 TO EOF
           MERGE SW ON DESCENDING KEY SW-K1
               COLLATING SEQUENCE FOR ALPHANUMERIC IS REV
               USING SQ1 SQ2
               OUTPUT PROCEDURE IS OP-A THROUGH OP-B
           OPEN OUTPUT SQ1 SQ2
           WRITE SQ1-R FROM "C1c5"
           WRITE SQ1-R FROM "A1a5"
           WRITE SQ2-R FROM "B1b6"
           CLOSE SQ1 SQ2
      *> L2: one KEY phrase naming two keys, KEY and COLLATING
      *>     omitted, SEQUENCE IS alphabet-name-1 alphabet-name-2.
           MERGE SW ASCENDING SW-K1 SW-K2
               SEQUENCE IS REV ALN
               USING SQ1 SQ2
               GIVING SQ3
           MOVE SPACES TO ACC MOVE 1 TO P MOVE 0 TO EOF
           OPEN INPUT SQ3
           PERFORM UNTIL EOF = 1
               READ SQ3 AT END MOVE 1 TO EOF
                   NOT AT END STRING " " SQ3-R DELIMITED BY SIZE
                                  INTO ACC WITH POINTER P
               END-READ
           END-PERFORM
           CLOSE SQ3
           DISPLAY "L2 SQ3" ACC(1:P - 1)
      *> L5: SEQUENCE IS alphabet-name-1 without alphabet-name-2.
           MERGE SW ON ASCENDING KEY SW-K1
               COLLATING SEQUENCE IS REV
               USING SQ1 SQ2
               GIVING SQ3
           MOVE SPACES TO ACC MOVE 1 TO P MOVE 0 TO EOF
           OPEN INPUT SQ3
           PERFORM UNTIL EOF = 1
               READ SQ3 AT END MOVE 1 TO EOF
                   NOT AT END STRING " " SQ3-R DELIMITED BY SIZE
                                  INTO ACC WITH POINTER P
               END-READ
           END-PERFORM
           CLOSE SQ3
           DISPLAY "L5 SQ3" ACC(1:P - 1)
      *> L4: both choice-indicator alternatives, NATIONAL first; an
      *>     output procedure range written with THRU.
           MOVE SPACES TO ACC MOVE 1 TO P
           MERGE SW ON ASCENDING KEY SW-K1
               COLLATING SEQUENCE FOR NATIONAL IS ALN
                                  FOR ALPHANUMERIC IS REV
               USING SQ1 SQ2
               OUTPUT PROCEDURE IS OP-C THRU OP-D
      *> L6: FOR NATIONAL IS alone; the inputs are rewritten in native
      *>     order, the sequence that applies to these keys (GR6).
           OPEN OUTPUT SQ1 SQ2
           WRITE SQ1-R FROM "A1a5"
           WRITE SQ1-R FROM "C1c5"
           WRITE SQ2-R FROM "B1b6"
           CLOSE SQ1 SQ2
           MERGE SW ON ASCENDING KEY SW-K1
               COLLATING SEQUENCE FOR NATIONAL IS ALN
               USING SQ1 SQ2
               GIVING SQ3
           MOVE SPACES TO ACC MOVE 1 TO P MOVE 0 TO EOF
           OPEN INPUT SQ3
           PERFORM UNTIL EOF = 1
               READ SQ3 AT END MOVE 1 TO EOF
                   NOT AT END STRING " " SQ3-R DELIMITED BY SIZE
                                  INTO ACC WITH POINTER P
               END-READ
           END-PERFORM
           CLOSE SQ3
           DISPLAY "L6 SQ3" ACC(1:P - 1)
           GOBACK.
       OP-A.
           PERFORM UNTIL EOF = 1
               RETURN SW RECORD INTO W
                   AT END MOVE 1 TO EOF
                   NOT AT END STRING " " W DELIMITED BY SIZE
                                  INTO ACC WITH POINTER P
               END-RETURN
           END-PERFORM
           DISPLAY "L3" ACC(1:P - 1).
       OP-B.
           DISPLAY "L3 OP-B".
       OP-C.
           RETURN SW RECORD AT END GO TO OP-D.
           STRING " " SW-R DELIMITED BY SIZE INTO ACC WITH POINTER P
           GO TO OP-C.
       OP-D.
           DISPLAY "L4" ACC(1:P - 1).
       END PROGRAM G2MRGFM.
      *>--- test
      *> id: g2mrgt4-merge-ties-format
      *> rules: [2002-GR-14.8.23.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.23.3 GR4 -- equal-key records are returned
      *> "a) Follows the order of the associated input files as
      *> specified in the MERGE statement. b) Is such that all records
      *> associated with one input file are returned prior to the
      *> return of records from another input file."
      *> One of the three USING files (F2) carries the FORMAT clause
      *> (§2002:13.16.22, variable-length records per §2002:13.3.4.2 SR5);
      *> §2002:14.8.23.2 SR9 admits it as a USING file, so the rule's
      *> "associated input files" include it.
      *> Data (key K ascending, every file already in order, so GR6 is
      *> not triggered):
      *>   F1: A F1-1 / A F1-2 / B F1-3
      *>   F2: A F2-1 / A F2-2 / B F2-3   (FORMAT CHARACTER DATA)
      *>   F3: A F3-1 / C F3-2
      *> MERGE 1 USING F2 F1 F3: the A ties in MERGE order F2, F1, F3,
      *>   each file's ties together (b): F2-1 F2-2 F1-1 F1-2 F3-1;
      *>   B ties F2-3 F1-3; then C F3-2.
      *> MERGE 2 USING F3 F1 F2: A ties F3-1 F1-1 F1-2 F2-1 F2-2;
      *>   B ties F1-3 F2-3; then C F3-2.
      *> A tie order taken from declaration order, from record arrival
      *> or from interleaving the files, or a FORMAT file read out of
      *> its place, prints a different sequence in one of the merges.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MRGT4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2mrgt4a.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "g2mrgt4b.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "g2mrgt4c.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SM ASSIGN TO "g2mrgt4s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 RECORD VARYING IN SIZE FROM 1 TO 6 CHARACTERS.
       01  F1-REC        PIC X(5).
       FD  F2 FORMAT CHARACTER DATA
              RECORD VARYING IN SIZE FROM 1 TO 6 CHARACTERS.
       01  F2-REC        PIC X(5).
       FD  F3 RECORD VARYING IN SIZE FROM 1 TO 6 CHARACTERS.
       01  F3-REC        PIC X(5).
       SD  SM RECORD VARYING IN SIZE FROM 1 TO 6 CHARACTERS.
       01  SM-REC.
           05  S-K       PIC X.
           05  S-TAG     PIC X(4).
       WORKING-STORAGE SECTION.
       01  EOF-SW        PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2 F3.
           MOVE "AF1-1" TO F1-REC WRITE F1-REC.
           MOVE "AF1-2" TO F1-REC WRITE F1-REC.
           MOVE "BF1-3" TO F1-REC WRITE F1-REC.
           MOVE "AF2-1" TO F2-REC WRITE F2-REC.
           MOVE "AF2-2" TO F2-REC WRITE F2-REC.
           MOVE "BF2-3" TO F2-REC WRITE F2-REC.
           MOVE "AF3-1" TO F3-REC WRITE F3-REC.
           MOVE "CF3-2" TO F3-REC WRITE F3-REC.
           CLOSE F1 F2 F3.
           DISPLAY "M1 F2 F1 F3".
           MERGE SM ON ASCENDING KEY S-K
               USING F2 F1 F3
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "M2 F3 F1 F2".
           MERGE SM ON ASCENDING KEY S-K
               USING F3 F1 F2
               OUTPUT PROCEDURE IS OUT-P.
           GOBACK.
       OUT-P.
           MOVE "N" TO EOF-SW.
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SM
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY S-K " " S-TAG
               END-RETURN
           END-PERFORM.
       END PROGRAM G2MRGT4.
      *>--- test
      *> id: g2mrg03-merge-collating-precedence
      *> rules: [2002-GR-14.8.23.3-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.23.3 GR5 - the alphanumeric and the national
      *> collating sequences for MERGE keys are "separately determined
      *> ... a) First, the collating sequence established by the
      *> COLLATING SEQUENCE phrase, if specified, in this MERGE
      *> statement. The collating sequence associated with
      *> alphabet-name-1 applies to key data items of class alphabetic
      *> and alphanumeric; the collating sequence associated with
      *> alphabet-name-2 applies to key data items of class national.
      *> b) Second, the collating sequences established as the program
      *> collating sequences."
      *> Five sequences, all different, so no leg passes on another's:
      *>   native A<B<C; program PRG-AN "BCA": B<C<A; program PRG-NAT
      *>   N"CAB": C<A<B; statement REV-AN "CBA": C<B<A; statement
      *>   REV-NAT N"BAC": B<A<C.
      *> (§2002:12.2.5.3 GR9 establishes PRG-AN/PRG-NAT as the
      *> program collating sequences.) Each leg writes its expected
      *> order s1 s2 s3 as F1 = s1 s3 and F2 = s2, in the order the
      *> leg's own sequence gives (§2002:14.8.23.3 GR6: input not
      *> ordered by "the collating sequence associated with the MERGE
      *> statement" leaves the merge undefined), and DISPLAYs the
      *> merged tags:
      *>   L1 alnum key, no phrase           -> GR5b PRG-AN : B C A
      *>   L2 alnum key, FOR ALPHANUMERIC    -> GR5a REV-AN : C B A
      *>   L3 national key, no phrase        -> GR5b PRG-NAT: C A B
      *>   L4 national key, FOR NATIONAL     -> GR5a REV-NAT: B A C
      *>   L5 national key, FOR ALPHANUMERIC only -> alphabet-name-1
      *>      does not reach a national key, GR5b PRG-NAT : C A B
      *>   L6 alnum key, IS REV-AN REV-NAT   -> GR5a REV-AN : C B A
      *>   L7 national key, IS REV-AN REV-NAT-> GR5a REV-NAT: B A C
      *> A merge under any other sequence takes a different head first
      *> (e.g. L1 natively gives B A C, L3 natively A C B), so each
      *> line fails if the wrong sequence is chosen for its class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MRG03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS PRG-AN PRG-NAT.
       SPECIAL-NAMES.
           ALPHABET PRG-AN IS "BCA"
           ALPHABET PRG-NAT FOR NATIONAL IS N"CAB"
           ALPHABET REV-AN IS "CBA"
           ALPHABET REV-NAT FOR NATIONAL IS N"BAC".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "g2mrg03w.tmp".
           SELECT F1 ASSIGN TO "g2mrg031.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "g2mrg032.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SNK PIC N(1).
          05 SAK PIC X(1).
          05 STG PIC X(1).
       FD F1.
       01 R1.
          05 R1N PIC N(1).
          05 R1A PIC X(1).
          05 R1T PIC X(1).
       FD F2.
       01 R2.
          05 R2N PIC N(1).
          05 R2A PIC X(1).
          05 R2T PIC X(1).
       WORKING-STORAGE SECTION.
       01 W-S1 PIC X.
       01 W-S2 PIC X.
       01 W-S3 PIC X.
       01 W-NAT PIC X VALUE "N".
       01 W-LINE PIC X(3).
       01 W-POS PIC 9.
       01 EOF-M PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           MOVE "N" TO W-NAT
           MOVE "B" TO W-S1 MOVE "C" TO W-S2 MOVE "A" TO W-S3
           PERFORM BUILD
           MERGE SW ON ASCENDING KEY SAK USING F1 F2
               OUTPUT PROCEDURE IS MOUT
           DISPLAY "L1=" W-LINE
           MOVE "C" TO W-S1 MOVE "B" TO W-S2 MOVE "A" TO W-S3
           PERFORM BUILD
           MERGE SW ON ASCENDING KEY SAK
               COLLATING SEQUENCE FOR ALPHANUMERIC IS REV-AN
               USING F1 F2
               OUTPUT PROCEDURE IS MOUT
           DISPLAY "L2=" W-LINE
           MOVE "Y" TO W-NAT
           MOVE "C" TO W-S1 MOVE "A" TO W-S2 MOVE "B" TO W-S3
           PERFORM BUILD
           MERGE SW ON ASCENDING KEY SNK USING F1 F2
               OUTPUT PROCEDURE IS MOUT
           DISPLAY "L3=" W-LINE
           MOVE "B" TO W-S1 MOVE "A" TO W-S2 MOVE "C" TO W-S3
           PERFORM BUILD
           MERGE SW ON ASCENDING KEY SNK
               COLLATING SEQUENCE FOR NATIONAL IS REV-NAT
               USING F1 F2
               OUTPUT PROCEDURE IS MOUT
           DISPLAY "L4=" W-LINE
           MOVE "C" TO W-S1 MOVE "A" TO W-S2 MOVE "B" TO W-S3
           PERFORM BUILD
           MERGE SW ON ASCENDING KEY SNK
               COLLATING SEQUENCE FOR ALPHANUMERIC IS REV-AN
               USING F1 F2
               OUTPUT PROCEDURE IS MOUT
           DISPLAY "L5=" W-LINE
           MOVE "N" TO W-NAT
           MOVE "C" TO W-S1 MOVE "B" TO W-S2 MOVE "A" TO W-S3
           PERFORM BUILD
           MERGE SW ON ASCENDING KEY SAK
               COLLATING SEQUENCE IS REV-AN REV-NAT
               USING F1 F2
               OUTPUT PROCEDURE IS MOUT
           DISPLAY "L6=" W-LINE
           MOVE "Y" TO W-NAT
           MOVE "B" TO W-S1 MOVE "A" TO W-S2 MOVE "C" TO W-S3
           PERFORM BUILD
           MERGE SW ON ASCENDING KEY SNK
               COLLATING SEQUENCE IS REV-AN REV-NAT
               USING F1 F2
               OUTPUT PROCEDURE IS MOUT
           DISPLAY "L7=" W-LINE
           GOBACK.
      *> F1 = s1 s3, F2 = s2. The key not under test is held constant.
       BUILD.
           OPEN OUTPUT F1
           MOVE W-S1 TO R1T
           PERFORM SET-R1
           WRITE R1
           MOVE W-S3 TO R1T
           PERFORM SET-R1
           WRITE R1
           CLOSE F1
           OPEN OUTPUT F2
           MOVE W-S2 TO R2T
           IF W-NAT = "Y"
               MOVE "x" TO R2A
               EVALUATE R2T
                   WHEN "A" MOVE N"A" TO R2N
                   WHEN "B" MOVE N"B" TO R2N
                   WHEN "C" MOVE N"C" TO R2N
               END-EVALUATE
           ELSE
               MOVE N"x" TO R2N
               MOVE R2T TO R2A
           END-IF
           WRITE R2
           CLOSE F2.
       SET-R1.
           IF W-NAT = "Y"
               MOVE "x" TO R1A
               EVALUATE R1T
                   WHEN "A" MOVE N"A" TO R1N
                   WHEN "B" MOVE N"B" TO R1N
                   WHEN "C" MOVE N"C" TO R1N
               END-EVALUATE
           ELSE
               MOVE N"x" TO R1N
               MOVE R1T TO R1A
           END-IF.
       MOUT.
           MOVE SPACES TO W-LINE
           MOVE 0 TO W-POS
           MOVE "N" TO EOF-M
           PERFORM UNTIL EOF-M = "Y"
               RETURN SW AT END MOVE "Y" TO EOF-M
                   NOT AT END
                       ADD 1 TO W-POS
                       MOVE STG TO W-LINE (W-POS:1)
               END-RETURN
           END-PERFORM.
       END PROGRAM G2MRG03.
      *>--- test
      *> id: g2mrgs6-merge-sequence-closes
      *> rules: [2002-GR-14.8.23.3-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.23.3 GR6 -- USING records out of KEY order: "the
      *> EC-SORT-MERGE-SEQUENCE exception condition is set to exist,
      *> all files associated with the MERGE statement are closed, and
      *> the results of the merge operation are undefined."
      *> Checking is enabled (§2002:7.2.19.3 GR4), so the fatal
      *> condition runs the USE procedure (§2002:14.5.12.1.2, item 2); the
      *> procedure ends with RESUME AT NEXT STATEMENT, so it does not
      *> complete normally (§2002:14.5.12.1.1, item 1) and control goes to
      *> the end of the MERGE (§2002:14.8.31.3 GR2). The MERGE has
      *> GIVING, so the statement that raised the condition is the
      *> MERGE itself. Every file associated with the MERGE (M-A, M-B,
      *> G-OUT) is then closed: a CLOSE of each is attempted for a
      *> file connector not in an open mode, I-O status 42
      *> (§2002:9.1.12.6), EC-I-O-LOGIC-ERROR, whose USE procedure
      *> also resumes at the next statement. The merged result
      *> (G-OUT's content) is undefined and is not shown.
      *> Leg 2 repeats the MERGE with an OUTPUT PROCEDURE in place of
      *> GIVING: GR6 makes no exception for it, so M-A and M-B are
      *> again closed (42); OUT-C is never reached by RETURN data that
      *> matters (results undefined) and prints nothing.
      *> Derived output, per leg (G = GIVING, O = OUTPUT PROCEDURE):
      *>   SM=EC-SORT-MERGE-SEQUENCE (31-character value, §2002:15.28.2 RV1)
      *>   AFTER-x
      *>   IO=EC-I-O-LOGIC-ERROR / MAS=42
      *>   IO=EC-I-O-LOGIC-ERROR / MBS=42
      *>   (leg G only) IO=EC-I-O-LOGIC-ERROR / GOS=42
      *> A MERGE that raised nothing would print no SM= line; one that
      *> left any of its files open would print 00 for that file and
      *> no IO= line before it.
       >>TURN EC-SORT-MERGE-SEQUENCE EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MRGS6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M-A ASSIGN TO "g2mrgs6a.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MAS.
           SELECT M-B ASSIGN TO "g2mrgs6b.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MBS.
           SELECT G-OUT ASSIGN TO "g2mrgs6g.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS GOS.
           SELECT S2 ASSIGN TO "g2mrgs6s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  M-A.
       01  A-REC         PIC X(3).
       FD  M-B.
       01  B-REC         PIC X(3).
       FD  G-OUT.
       01  G-REC         PIC X(3).
       SD  S2.
       01  S2-REC        PIC X(3).
       WORKING-STORAGE SECTION.
       01  MAS           PIC XX.
       01  MBS           PIC XX.
       01  GOS           PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SM SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-SEQUENCE.
       D-SM-P.
           DISPLAY "SM=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       D-IO SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D-IO-P.
           DISPLAY "IO=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT M-A M-B.
           MOVE "BBB" TO A-REC.
           WRITE A-REC.
           MOVE "AAA" TO A-REC.
           WRITE A-REC.
           MOVE "CCC" TO B-REC.
           WRITE B-REC.
           CLOSE M-A M-B.
           MERGE S2 ON ASCENDING KEY S2-REC
               USING M-A M-B GIVING G-OUT.
           DISPLAY "AFTER-G".
           CLOSE M-A.
           DISPLAY "MAS=" MAS.
           CLOSE M-B.
           DISPLAY "MBS=" MBS.
           CLOSE G-OUT.
           DISPLAY "GOS=" GOS.
           MERGE S2 ON ASCENDING KEY S2-REC
               USING M-A M-B OUTPUT PROCEDURE IS OUT-C.
           DISPLAY "AFTER-O".
           CLOSE M-A.
           DISPLAY "MAS=" MAS.
           CLOSE M-B.
           DISPLAY "MBS=" MBS.
           GOBACK.
       OUT-C.
           CONTINUE.
       END PROGRAM G2MRGS6.
      *>--- test
      *> id: pb5612_merge_sequence_normal_completion_2002
      *> rules: [2002-GR-14.8.23.3-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5612 (VCR row 7.133); the repro of the golden-2002-9
      *> integrator (the kb/Work PB5612 addendum of 2026-11-15).
      *> §2002:14.8.23.3 GR6 (cite.py --check): USING records out of
      *> KEY order: "the EC-SORT-MERGE-SEQUENCE exception condition is
      *> set to exist, all files associated with the MERGE statement
      *> are closed". EC-SORT-MERGE-SEQUENCE is Fatal and checking is
      *> on, so the fatal exception procedure decides
      *> (§2002:14.5.12.1.2 GR2, cite.py --check): "If execution of
      *> the declarative completes normally the execution of the run
      *> unit is terminated abnormally"; the 2002 text has no item for
      *> a SORT or MERGE statement. D-SM ends with no RESUME, so it
      *> completes normally. Expected: "SM=EC-SORT-MERGE-SEQUENCE",
      *> then the run unit ends (stderr and exit status are not
      *> compared): "AFTER" is never displayed (the 2023 reading of
      *> §2023:14.6.13.1.3 GR2 prints it and the CLOSE results; the
      *> resuming twin is g2mrgs6-merge-sequence-closes).
       >>TURN EC-SORT-MERGE-SEQUENCE EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5612MS2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M-A ASSIGN TO "pb5612ms2a.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MAS.
           SELECT M-B ASSIGN TO "pb5612ms2b.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MBS.
           SELECT G-OUT ASSIGN TO "pb5612ms2g.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS GOS.
           SELECT S2 ASSIGN TO "pb5612ms2s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  M-A.
       01  A-REC         PIC X(3).
       FD  M-B.
       01  B-REC         PIC X(3).
       FD  G-OUT.
       01  G-REC         PIC X(3).
       SD  S2.
       01  S2-REC        PIC X(3).
       WORKING-STORAGE SECTION.
       01  MAS           PIC XX.
       01  MBS           PIC XX.
       01  GOS           PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SM SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-SEQUENCE.
       D-SM-P.
           DISPLAY "SM=" FUNCTION EXCEPTION-STATUS.
       D-IO SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D-IO-P.
           DISPLAY "IO=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT M-A M-B.
           MOVE "BBB" TO A-REC.
           WRITE A-REC.
           MOVE "AAA" TO A-REC.
           WRITE A-REC.
           MOVE "CCC" TO B-REC.
           WRITE B-REC.
           CLOSE M-A M-B.
           MERGE S2 ON ASCENDING KEY S2-REC
               USING M-A M-B GIVING G-OUT.
           DISPLAY "AFTER".
           CLOSE M-A.
           DISPLAY "MAS=" MAS.
           CLOSE M-B.
           DISPLAY "MBS=" MBS.
           CLOSE G-OUT.
           DISPLAY "GOS=" GOS.
           GOBACK.
       END PROGRAM PB5612MS2.
      *>--- test
      *> id: g2mrg01-merge-anywhere-but-declaratives
      *> rules: [2002-SR-14.8.23.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.23.2 SR1 - "A MERGE statement may appear anywhere in
      *> the procedure division except in the declaratives portion."
      *> 2002 forbids only the declaratives portion, so a MERGE written
      *> inside a MERGE output procedure (MOUT) and inside a SORT input
      *> procedure (SIN) is accepted. §2002:14.8.23.3 GR8 forbids only
      *> EXECUTING a MERGE from an output procedure's range, so those two
      *> MERGEs sit behind a condition that is never true. A refusal of
      *> either (the 2023 rule's ban) fails the case.
      *> The MERGEs that execute, in the main paragraph and in a
      *> PERFORMed section, merge F1 (A001 C003) and F2 (B002 D004) in
      *> ascending key order (§2002:14.8.23.3 GR3a):
      *>   M=A001..D004 from the output procedure MOUT,
      *>   S=Y008 S=Z009 from the SORT whose input procedure is SIN,
      *>   G=A001..D004 from the MERGE in section PM, GIVING F4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MRG01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "g2mrg01w.tmp".
           SELECT SW2 ASSIGN TO "g2mrg01v.tmp".
           SELECT F1 ASSIGN TO "g2mrg011.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "g2mrg012.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "g2mrg013.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F4 ASSIGN TO "g2mrg014.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC X(4).
       SD SW2.
       01 SR2.
          05 SK2 PIC X(4).
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD F3.
       01 R3 PIC X(4).
       FD F4.
       01 R4 PIC X(4).
       WORKING-STORAGE SECTION.
       01 NEVER PIC X VALUE "N".
       01 EOF-M PIC X VALUE "N".
       01 EOF-F PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN SECTION.
       M0.
           OPEN OUTPUT F1.
           MOVE "A001" TO R1.
           WRITE R1.
           MOVE "C003" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "B002" TO R2.
           WRITE R2.
           MOVE "D004" TO R2.
           WRITE R2.
           CLOSE F2.
           MERGE SW ON ASCENDING KEY SK USING F1 F2
               OUTPUT PROCEDURE IS MOUT.
           SORT SW2 ON ASCENDING KEY SK2
               INPUT PROCEDURE IS SIN GIVING F3.
           OPEN INPUT F3.
           MOVE "N" TO EOF-F.
           PERFORM UNTIL EOF-F = "Y"
               READ F3 AT END MOVE "Y" TO EOF-F
                   NOT AT END DISPLAY "S=" R3
               END-READ
           END-PERFORM.
           CLOSE F3.
           PERFORM PM.
           OPEN INPUT F4.
           MOVE "N" TO EOF-F.
           PERFORM UNTIL EOF-F = "Y"
               READ F4 AT END MOVE "Y" TO EOF-F
                   NOT AT END DISPLAY "G=" R4
               END-READ
           END-PERFORM.
           CLOSE F4.
           GOBACK.
       MOUT SECTION.
       MO1.
           PERFORM UNTIL EOF-M = "Y"
               RETURN SW AT END MOVE "Y" TO EOF-M
                   NOT AT END DISPLAY "M=" SK
               END-RETURN
           END-PERFORM.
           IF NEVER = "Y"
               MERGE SW2 ON ASCENDING KEY SK2 USING F1 F2 GIVING F4
           END-IF.
       SIN SECTION.
       SI1.
           MOVE "Z009" TO SR2.
           RELEASE SR2.
           MOVE "Y008" TO SR2.
           RELEASE SR2.
           IF NEVER = "Y"
               MERGE SW ON ASCENDING KEY SK USING F1 F2 GIVING F4
           END-IF.
       PM SECTION.
       PM1.
           MERGE SW ON ASCENDING KEY SK USING F1 F2 GIVING F4.
       END PROGRAM G2MRG01.
      *>--- test
      *> id: g2mrg02-merge-in-declaratives
      *> rules: [2002-SR-14.8.23.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.23.2 SR1 - "A MERGE statement may appear anywhere in
      *> the procedure division except in the declaratives portion."
      *> The MERGE in the USE procedure D1 is in the declaratives
      *> portion and is refused at its line. The accepted placements are
      *> g2mrg01-merge-anywhere-but-declaratives.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MRG02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "g2mrg02w.tmp".
           SELECT F1 ASSIGN TO "g2mrg021.dat".
           SELECT F2 ASSIGN TO "g2mrg022.dat".
           SELECT F3 ASSIGN TO "g2mrg023.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC X(4).
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD F3.
       01 R3 PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F3.
       D1-P.
           MERGE SW ON ASCENDING KEY SK USING F1 F2 GIVING F3.
       END DECLARATIVES.
       MAIN SECTION.
       M0.
           DISPLAY "X".
           STOP RUN.
       END PROGRAM G2MRG02.
      *>--- test
      *> id: g2mrg-key-beyond-minimum-record
      *> rules: [2002-SR-14.8.23.2-4]
      *> portable: unverified
      *>---
      *> §2002:14.8.23.2 SR4g - "If the file referenced by file-name-1
      *>   contains variable-length records, all the data items
      *>   identified by key data-names shall be contained within the
      *>   first x bytes of the record, where x equals the minimum
      *>   record size specified for the file referenced by
      *>   file-name-1." SW varies from 4 to 8 characters and the key
      *>   SB occupies bytes 5..8, beyond the minimum 4: the MERGE is
      *>   refused at the MERGE line. Every other rule holds: SR3 (the
      *>   8-byte USING records lie within 4..8), SR4a (SB is in SW's
      *>   record), SR4c/d/f (alphanumeric, fixed length, no OCCURS).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MRGKG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "g2mrgkg.tmp".
           SELECT MI1 ASSIGN TO "g2mrgkg1.dat".
           SELECT MI2 ASSIGN TO "g2mrgkg2.dat".
           SELECT MO1 ASSIGN TO "g2mrgkgo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01 SR.
          05 SA PIC X(4).
          05 SB PIC X(4).
       FD MI1.
       01 M1R PIC X(8).
       FD MI2.
       01 M2R PIC X(8).
       FD MO1.
       01 MOR PIC X(8).
       PROCEDURE DIVISION.
       M-0.
           MERGE SW ASCENDING KEY SB USING MI1 MI2 GIVING MO1
           STOP RUN.
