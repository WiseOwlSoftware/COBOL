*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1139_sort_collating_word_optional
*> rules: [FMT-14.9.24.2, FMT-14.9.40.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1139 - THE WORD COLLATING OF THE SORT/MERGE COLLATING SEQUENCE PHRASE IS OPTIONAL: NOT A LENIENCY.
      *>   The general format (14.9.40.2, 14.9.24.2) prints `COLLATING SEQUENCE` with only SEQUENCE underlined; ISO
      *>   5.2.2 (keywords are underlined and required) and 5.2.3 (optional words are not underlined) make the
      *>   underlining, not the absence of brackets, what requires a word. The finding that `SEQUENCE IS
      *>   alphabet-name` is "a nonstandard extension (leniency L5) accepted silently" read the unbracketed COLLATING as
      *>   required; the underlining says otherwise, and CCVS85 ST139A (a conforming program) writes the short form.
      *> WHY EACH LEG CAN FAIL (expected values derived from the rules):
      *>   REV-A is ALPHABET "Z" THRU "A", which gives Z the lowest position and A the highest (12.3.7.4), so a table
      *>   of the three letters A, C, B sorted ASCENDING under it reads C, B, A in BOTH spellings.
      *>   1  SORT TE ASCENDING SEQUENCE IS REV-A         -> CBA (the word omitted, §2023:14.9.40.4 GR5a)
      *>   2  SORT TE ASCENDING COLLATING SEQUENCE IS REV-A -> CBA (the word written)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139CW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV-A IS "Z" THRU "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ACB" TO TBL
           SORT TE ASCENDING SEQUENCE IS REV-A
           DISPLAY "1 " TBL
           MOVE "ACB" TO TBL
           SORT TE ASCENDING COLLATING SEQUENCE IS REV-A
           DISPLAY "2 " TBL
           GOBACK.
END PROGRAM PB1139CW.
*>--- test
*> id: pb1140_sort_merge_short_record_fill
*> rules: [GR-14.9.24.4-2, GR-14.9.24.4-13, GR-14.9.40.4-7, GR-14.9.40.4-16]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1140 - WHICH SPACE FILLS A SHORT RECORD OF A SORT/MERGE
      *> TRANSFER. 14.9.40.4 GR7 (USING) and GR16 (GIVING), and the
      *> MERGE twins 14.9.24.4 GR2 and GR13, space-fill a record that has
      *> fewer character positions than the fixed length of the file it
      *> moves to, "as follows: a) If there is only one record
      *> description entry associated with the file ... and that record
      *> is described as a national data item or as an elementary data
      *> item of usage national and of category numeric, numeric-edited,
      *> or boolean, the record is filled with national space
      *> characters. ... c) Otherwise, the record is filled with
      *> alphanumeric space characters."  (b) needs SELECT WHEN, which
      *> WiseOwl COBOL declines by name - Annex A.4.8 - so it cannot arise.
      *> A national space is the two bytes 00 20 (D-N1, UTF-16BE) and an
      *> alphanumeric space the one byte 20, so every leg below is read
      *> BYTE BY BYTE through an alphanumeric record that shares the area
      *> (9.1.2) or through an X(6) readback of the written file:
      *>   U1 USING FN, one record N(2), into a 6-byte SD: a) -> the two
      *>      bytes after the 4-byte record are 00 20  -> ORD 001 033
      *>   U2 USING FA, one record X(4): c) -> 20 20   -> ORD 033 033
      *>   G1 GIVING GNUM, one record PIC 9(3) USAGE NATIONAL: a) (an
      *>      elementary usage-national numeric item) -> 00 31 00 20 00 20
      *>   G2 GIVING GNAT, one record N(3): a)             -> same bytes
      *>   G3 GIVING GMUL, two records (N(3) and X(6)), no SELECT WHEN:
      *>      c) -> 00 31 20 20 20 20 (the national record is NOT the
      *>      only description, so the alphanumeric space applies)
      *>   G4 GIVING GALN, one record X(6): c)             -> 00 31 20 20 20 20
      *>   M1 MERGE ... GIVING GNUM2 / GMUL2 from a VARYING 4-TO-6 SD: the
      *>      4-byte records stay 4 bytes (a varying SD has no fixed length
      *>      to fill) and the MERGE GR13 a) / c) fill happens on the way
      *>      out: 00 58 00 58 00 20 versus 00 58 00 58 20 20
      *> The SD of G1-G4 (SG) is VARYING 2 TO 6 so that its 2-byte record STAYS 2 bytes for the fill to act on: an SD
      *> with no RECORD clause is the implied Format 1, whose every record is the largest description's size, so a
      *> RELEASE of the short description would send the whole 6-byte area and nothing would be short (kb/Work PB322 F,
      *> docs/CONFORMANCE.md DOC-A.1-147). The range 2..6 sits inside the GIVING files' fixed 6 bytes (SR11), and the
      *> key is SG-SHORT, the 2 bytes every record has (§2023:14.9.40.3 SR6 g: a key lies within the SD's minimum size).
      *> A leg fails if the fill is the alphanumeric space everywhere
      *> (U1, G1, M1 wrong), the national space everywhere (G3, M1 wrong),
      *> or taken from the connector's any-national-record flag (G3 wrong).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1140FILL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FN ASSIGN TO "pb1140fn.dat".
           SELECT FN2 ASSIGN TO "pb1140fn2.dat".
           SELECT FA ASSIGN TO "pb1140fa.dat".
           SELECT GNUM ASSIGN TO "pb1140gn.dat".
           SELECT GNAT ASSIGN TO "pb1140gt.dat".
           SELECT GMUL ASSIGN TO "pb1140gm.dat".
           SELECT GALN ASSIGN TO "pb1140ga.dat".
           SELECT GNUM2 ASSIGN TO "pb1140hn.dat".
           SELECT GMUL2 ASSIGN TO "pb1140hm.dat".
           SELECT BACK ASSIGN TO "pb1140gn.dat".
           SELECT BACKT ASSIGN TO "pb1140gt.dat".
           SELECT BACKM ASSIGN TO "pb1140gm.dat".
           SELECT BACKA ASSIGN TO "pb1140ga.dat".
           SELECT BACKH ASSIGN TO "pb1140hn.dat".
           SELECT BACKI ASSIGN TO "pb1140hm.dat".
           SELECT SN ASSIGN TO "pb1140sn.tmp".
           SELECT SG ASSIGN TO "pb1140sg.tmp".
           SELECT SM ASSIGN TO "pb1140sm.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD FN.
       01 FN-REC PIC N(2).
       FD FN2.
       01 FN2-REC PIC N(2).
       FD FA.
       01 FA-REC PIC X(4).
       FD GNUM.
       01 GNUM-REC PIC 9(3) USAGE NATIONAL.
       FD GNAT.
       01 GNAT-REC PIC N(3).
       FD GMUL.
       01 GMUL-N PIC N(3).
       01 GMUL-X PIC X(6).
       FD GALN.
       01 GALN-REC PIC X(6).
       FD GNUM2.
       01 GNUM2-REC PIC 9(3) USAGE NATIONAL.
       FD GMUL2.
       01 GMUL2-N PIC N(3).
       01 GMUL2-X PIC X(6).
       FD BACK.
       01 BACK-REC PIC X(6).
       FD BACKT.
       01 BACKT-REC PIC X(6).
       FD BACKM.
       01 BACKM-REC PIC X(6).
       FD BACKA.
       01 BACKA-REC PIC X(6).
       FD BACKH.
       01 BACKH-REC PIC X(6).
       FD BACKI.
       01 BACKI-REC PIC X(6).
       SD SN.
       01 SN-REC.
          05 SN-K PIC N(2).
          05 SN-T PIC N(1).
       01 SN-X PIC X(6).
       SD SG
          RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS.
       01 SG-LONG PIC N(3).
       01 SG-SHORT PIC N(1).
       SD SM
          RECORD IS VARYING IN SIZE FROM 4 TO 6 CHARACTERS.
       01 SM-REC.
          05 SM-K PIC N(2).
          05 SM-T PIC N(1).
       WORKING-STORAGE SECTION.
       01 W-I PIC 99.
       01 W-O PIC 9(3).
       01 W-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FN.
           MOVE N"YY" TO FN-REC. WRITE FN-REC.
           MOVE N"XX" TO FN-REC. WRITE FN-REC.
           CLOSE FN.
           SORT SN ON ASCENDING KEY SN-K USING FN
               OUTPUT PROCEDURE SHOW-N.
           OPEN OUTPUT FA.
           MOVE "YYYY" TO FA-REC. WRITE FA-REC.
           CLOSE FA.
           SORT SN ON ASCENDING KEY SN-K USING FA
               OUTPUT PROCEDURE SHOW-N.
           SORT SG ON ASCENDING KEY SG-SHORT
               INPUT PROCEDURE REL-SHORT
               GIVING GNUM GNAT GMUL GALN.
           OPEN OUTPUT FN.
           MOVE N"XX" TO FN-REC. WRITE FN-REC.
           CLOSE FN.
           OPEN OUTPUT FN2.
           MOVE N"YY" TO FN2-REC. WRITE FN2-REC.
           CLOSE FN2.
           MERGE SM ON ASCENDING KEY SM-K USING FN FN2
               GIVING GNUM2 GMUL2.
           PERFORM DUMP-ALL.
           GOBACK.
       SHOW-N.
           MOVE "N" TO W-EOF.
           PERFORM UNTIL W-EOF = "Y"
               RETURN SN AT END MOVE "Y" TO W-EOF
               NOT AT END
                   MOVE FUNCTION ORD(SN-X(5:1)) TO W-O
                   DISPLAY "T5=" W-O
                   MOVE FUNCTION ORD(SN-X(6:1)) TO W-O
                   DISPLAY "T6=" W-O
               END-RETURN
           END-PERFORM.
       REL-SHORT.
           MOVE N"1" TO SG-SHORT. RELEASE SG-SHORT.
           MOVE N"9" TO SG-SHORT. RELEASE SG-SHORT.
       DUMP-ALL.
           OPEN INPUT BACK.
           READ BACK AT END DISPLAY "EOF".
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 6
               MOVE FUNCTION ORD(BACK-REC(W-I:1)) TO W-O
               DISPLAY "G1 B" W-I "=" W-O
           END-PERFORM.
           CLOSE BACK.
           OPEN INPUT BACKT.
           READ BACKT AT END DISPLAY "EOF".
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 6
               MOVE FUNCTION ORD(BACKT-REC(W-I:1)) TO W-O
               DISPLAY "G2 B" W-I "=" W-O
           END-PERFORM.
           CLOSE BACKT.
           OPEN INPUT BACKM.
           READ BACKM AT END DISPLAY "EOF".
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 6
               MOVE FUNCTION ORD(BACKM-REC(W-I:1)) TO W-O
               DISPLAY "G3 B" W-I "=" W-O
           END-PERFORM.
           CLOSE BACKM.
           OPEN INPUT BACKA.
           READ BACKA AT END DISPLAY "EOF".
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 6
               MOVE FUNCTION ORD(BACKA-REC(W-I:1)) TO W-O
               DISPLAY "G4 B" W-I "=" W-O
           END-PERFORM.
           CLOSE BACKA.
           OPEN INPUT BACKH.
           READ BACKH AT END DISPLAY "EOF".
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 6
               MOVE FUNCTION ORD(BACKH-REC(W-I:1)) TO W-O
               DISPLAY "M1N B" W-I "=" W-O
           END-PERFORM.
           CLOSE BACKH.
           OPEN INPUT BACKI.
           READ BACKI AT END DISPLAY "EOF".
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 6
               MOVE FUNCTION ORD(BACKI-REC(W-I:1)) TO W-O
               DISPLAY "M1A B" W-I "=" W-O
           END-PERFORM.
           CLOSE BACKI.
END PROGRAM PB1140FILL.
*>--- test
*> id: pb1917_merge_fixed_sd_short_record_fill
*> rules: [GR-14.9.24.4-2, GR-14.9.24.4-7]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1917 - THE MERGE USING ARM OF THE SHORT-RECORD FILL, INTO A FIXED-LENGTH MERGE FILE.
      *> pb1140_sort_merge_short_record_fill runs the SORT legs of the fill and a MERGE leg whose SD is VARYING, so the
      *> fill there happens on the GIVING side (GR13); this test runs the MERGE USING side, GR2 of 14.9.24.4:
      *>   cite.py --check 14.9.24.4 "If the file referenced by file-name-1 contains only fixed-length records, any
      *>     record in the file referenced by file-name-2 or file-name-3 containing fewer character positions than that
      *>     fixed length is space filled on the right to that fixed length" -> OK §2023:14.9.24.4 GR2
      *>   cite.py --check 14.9.24.4 "a) If there is only one record description entry associated with the file
      *>     referenced by file-name-2 or file-name-3 and that record is described as a national data item or as an
      *>     elementary data item of usage national and of category numeric, numeric-edited, or boolean, the record is
      *>     filled with national space characters." -> OK §2023:14.9.24.4 GR2a
      *>   cite.py --check 14.9.24.4 "c) Otherwise, the record is filled with alphanumeric space characters."
      *>     -> OK §2023:14.9.24.4 GR2c
      *> (b) needs SELECT WHEN, which WiseOwl COBOL declines by name - Annex A.4.8 - so it cannot arise.) A national
      *> space is the two bytes 00 20 (UTF-16BE) and an alphanumeric space the one byte 20. Every SD below is FIXED: no
      *> RECORD VARYING clause, so its records are all its description's 6 bytes, and each 4-byte USING record is
      *> shorter than that. The GIVING files are fixed 6 bytes too, so nothing fills on their side, and every merged
      *> record is read back BYTE BY BYTE through an X(6) record (ORD gives byte + 1: 00 -> 001, 20 -> 033).
      *>   N  MERGE USING UN1 (one record N(2): "XX" = 00 58 00 58) and UN2 (one record PIC 9(2) USAGE NATIONAL:
      *>      "12" = 00 31 00 32, an elementary usage-national item of numeric category) GIVING GN. Both files meet
      *>      GR2 a), so the two bytes after each 4-byte record are 00 20. The national key order puts "12" first:
      *>        001 050 001 051 001 033   then   001 089 001 089 001 033
      *>   A  MERGE USING UA1 UA2 (one record X(4) each: "AAAA", "BBBB") into an alphanumeric-key SD: GR2 c), 20 20:
      *>        066 066 066 066 033 033   then   067 067 067 067 033 033
      *>   M  MERGE USING UM1 UM2 (TWO record descriptions each, N(2) and X(4); the program writes the national one
      *>      "YY", "ZZ"): the national record is not the ONLY description, so GR2 a) does not apply and c) does:
      *>        001 090 001 090 033 033   then   001 091 001 091 033 033
      *>   O  the same national files with an OUTPUT PROCEDURE instead of GIVING: the RETURNed record, read in the SD's
      *>      own area, already carries 00 20 in bytes 5 and 6 (the fill is the USING side's, GR2, not the GIVING's):
      *>        OP5=001 OP6=033, twice
      *>   X  EXCEPTION PATH, GR7 a): MERGE USING UD1 MISS GIVING GX, where MISS is a non-optional file that is not
      *>      there. Its implicit OPEN INPUT is I-O status 35 (cite.py --check 9.1.13.6 "I-O status = 35" -> OK
      *>      §2023:9.1.13.6 GR5), which is fatal (9.1.13.1), the MERGE statement ends at that OPEN, and the program has a
      *>      FILE STATUS clause for MISS so it continues (docs/CONFORMANCE.md DOC-A.1-103): MISS-ST = 35, the
      *>      GIVING file GX was never opened by the terminated statement (GX-ST still spaces), and OPEN INPUT GX
      *>      afterwards is 35 again - no merged record, filled or not, reached it.
      *> A leg fails if the fill is the alphanumeric space everywhere (N and O wrong), the national space everywhere
      *> (A and M wrong), taken from whether ANY of the connector's records is national (M wrong), or lost on the MERGE
      *> USING arm (the 4-byte record reaches the SD short or filled with zero bytes: bytes 5 and 6 would not be a space).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1917MERGEFILL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT UN1 ASSIGN TO "pb1917un1.dat".
           SELECT UN2 ASSIGN TO "pb1917un2.dat".
           SELECT UA1 ASSIGN TO "pb1917ua1.dat".
           SELECT UA2 ASSIGN TO "pb1917ua2.dat".
           SELECT UM1 ASSIGN TO "pb1917um1.dat".
           SELECT UM2 ASSIGN TO "pb1917um2.dat".
           SELECT UD1 ASSIGN TO "pb1917ud1.dat".
           SELECT UD2 ASSIGN TO "pb1917ud2.dat".
           SELECT MISS ASSIGN TO "pb1917-never-written.dat"
               FILE STATUS IS MISS-ST.
           SELECT GN ASSIGN TO "pb1917gn.dat".
           SELECT GA ASSIGN TO "pb1917ga.dat".
           SELECT GM ASSIGN TO "pb1917gm.dat".
           SELECT GX ASSIGN TO "pb1917gx.dat" FILE STATUS IS GX-ST.
           SELECT BN ASSIGN TO "pb1917gn.dat".
           SELECT BA ASSIGN TO "pb1917ga.dat".
           SELECT BM ASSIGN TO "pb1917gm.dat".
           SELECT BX ASSIGN TO "pb1917gx.dat" FILE STATUS IS BX-ST.
           SELECT SN ASSIGN TO "pb1917sn.tmp".
           SELECT SA ASSIGN TO "pb1917sa.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD UN1.
       01 UN1-REC PIC N(2).
       FD UN2.
       01 UN2-REC PIC 9(2) USAGE NATIONAL.
       FD UA1.
       01 UA1-REC PIC X(4).
       FD UA2.
       01 UA2-REC PIC X(4).
       FD UM1.
       01 UM1-N PIC N(2).
       01 UM1-X PIC X(4).
       FD UM2.
       01 UM2-N PIC N(2).
       01 UM2-X PIC X(4).
       FD UD1.
       01 UD1-REC PIC N(2).
       FD UD2.
       01 UD2-REC PIC N(2).
       FD MISS.
       01 MISS-REC PIC N(2).
       FD GN.
       01 GN-REC PIC X(6).
       FD GA.
       01 GA-REC PIC X(6).
       FD GM.
       01 GM-REC PIC X(6).
       FD GX.
       01 GX-REC PIC X(6).
       FD BN.
       01 BN-REC PIC X(6).
       FD BA.
       01 BA-REC PIC X(6).
       FD BM.
       01 BM-REC PIC X(6).
       FD BX.
       01 BX-REC PIC X(6).
       SD SN.
       01 SN-REC.
          05 SN-K PIC N(2).
          05 SN-T PIC N(1).
       01 SN-X PIC X(6).
       SD SA.
       01 SA-REC.
          05 SA-K PIC X(4).
          05 SA-T PIC X(2).
       WORKING-STORAGE SECTION.
       01 W-I PIC 99.
       01 W-O PIC 9(3).
       01 W-EOF PIC X VALUE "N".
       01 MISS-ST PIC XX VALUE SPACES.
       01 GX-ST PIC XX VALUE SPACES.
       01 BX-ST PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT UN1.
           MOVE N"XX" TO UN1-REC. WRITE UN1-REC.
           CLOSE UN1.
           OPEN OUTPUT UN2.
           MOVE N"12" TO UN2-REC. WRITE UN2-REC.
           CLOSE UN2.
           MERGE SN ON ASCENDING KEY SN-K USING UN1 UN2 GIVING GN.
           OPEN OUTPUT UA1.
           MOVE "AAAA" TO UA1-REC. WRITE UA1-REC.
           CLOSE UA1.
           OPEN OUTPUT UA2.
           MOVE "BBBB" TO UA2-REC. WRITE UA2-REC.
           CLOSE UA2.
           MERGE SA ON ASCENDING KEY SA-K USING UA1 UA2 GIVING GA.
           OPEN OUTPUT UM1.
           MOVE N"YY" TO UM1-N. WRITE UM1-N.
           CLOSE UM1.
           OPEN OUTPUT UM2.
           MOVE N"ZZ" TO UM2-N. WRITE UM2-N.
           CLOSE UM2.
           MERGE SN ON ASCENDING KEY SN-K USING UM1 UM2 GIVING GM.
           OPEN OUTPUT UD1.
           MOVE N"XX" TO UD1-REC. WRITE UD1-REC.
           CLOSE UD1.
           OPEN OUTPUT UD2.
           MOVE N"YY" TO UD2-REC. WRITE UD2-REC.
           CLOSE UD2.
           MERGE SN ON ASCENDING KEY SN-K USING UD1 UD2
               OUTPUT PROCEDURE SHOW-N.
           MERGE SN ON ASCENDING KEY SN-K USING UD1 MISS GIVING GX.
           DISPLAY "MISS-ST=" MISS-ST.
           DISPLAY "GX-ST=[" GX-ST "]".
           PERFORM DUMP-ALL.
           GOBACK.
       SHOW-N.
           MOVE "N" TO W-EOF.
           PERFORM UNTIL W-EOF = "Y"
               RETURN SN AT END MOVE "Y" TO W-EOF
               NOT AT END
                   MOVE FUNCTION ORD(SN-X(5:1)) TO W-O
                   DISPLAY "OP5=" W-O
                   MOVE FUNCTION ORD(SN-X(6:1)) TO W-O
                   DISPLAY "OP6=" W-O
               END-RETURN
           END-PERFORM.
       DUMP-ALL.
           OPEN INPUT BN.
           PERFORM 2 TIMES
               READ BN AT END DISPLAY "EOF"
               END-READ
               PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 6
                   MOVE FUNCTION ORD(BN-REC(W-I:1)) TO W-O
                   DISPLAY "N B" W-I "=" W-O
               END-PERFORM
           END-PERFORM.
           CLOSE BN.
           OPEN INPUT BA.
           PERFORM 2 TIMES
               READ BA AT END DISPLAY "EOF"
               END-READ
               PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 6
                   MOVE FUNCTION ORD(BA-REC(W-I:1)) TO W-O
                   DISPLAY "A B" W-I "=" W-O
               END-PERFORM
           END-PERFORM.
           CLOSE BA.
           OPEN INPUT BM.
           PERFORM 2 TIMES
               READ BM AT END DISPLAY "EOF"
               END-READ
               PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 6
                   MOVE FUNCTION ORD(BM-REC(W-I:1)) TO W-O
                   DISPLAY "M B" W-I "=" W-O
               END-PERFORM
           END-PERFORM.
           CLOSE BM.
           OPEN INPUT BX.
           DISPLAY "BX-ST=" BX-ST.
END PROGRAM PB1917MERGEFILL.
*>--- test
*> id: pb678-sort-collating-for-forms-at-85
*> rules: [GR-14.9.24.4-5, GR-14.9.40.4-5]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.40.2 - the SORT/MERGE COLLATING SEQUENCE phrase's FOR ALPHANUMERIC /
*> FOR NATIONAL forms (and the bare alphabet-name-2 second word) are COBOL-2002 introductions:
*> alphabet-name-2 exists to name the sequence for keys of class NATIONAL (14.9.40.3 SR2 +
*> 14.9.40.4 GR5a) and the national class arrived in 2002. At --std 85 the version-conformance
*> pass rejects on recognition (COBOL0872).
*>
*> THIS CASE EXISTS BECAUSE THE GATE BECAME LOAD-BEARING (kb/Work PB678). Until PB678 the binder
*> resolved and validated alphabet-name-2 and then THREW IT AWAY, so the gate guarded nothing an
*> execution could observe; now the resolved sequence reaches the key comparator, and this is the
*> only thing standing between a COBOL-85 compilation and a 2002 phrase. The key here is
*> deliberately ALPHANUMERIC so 0872 is the ONLY verdict - a national key would also draw the
*> national-class gate and hide which rule did the rejecting.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB678SRT85AN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET REV-AN IS "CBA".
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SF ASSIGN TO "pb678srt85.tmp".
DATA DIVISION.
FILE SECTION.
SD SF.
01 SR.
   05 SAK PIC X(1).
   05 SP  PIC X(3).
WORKING-STORAGE SECTION.
01 DONE-FLAG PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN.
    SORT SF ON ASCENDING KEY SAK
        COLLATING SEQUENCE FOR ALPHANUMERIC IS REV-AN
        INPUT PROCEDURE IS FEED
        OUTPUT PROCEDURE IS DRAIN.
    STOP RUN.
FEED.
    MOVE "B" TO SAK. MOVE "BBB" TO SP.
    RELEASE SR.
    MOVE "A" TO SAK. MOVE "AAA" TO SP.
    RELEASE SR.
DRAIN.
    PERFORM UNTIL DONE-FLAG = "Y"
        RETURN SF RECORD
            AT END MOVE "Y" TO DONE-FLAG
            NOT AT END DISPLAY SP
        END-RETURN
    END-PERFORM.
*>--- test
*> id: pb678_sort_national_key_collating
*> rules: [GR-14.9.24.4-5, GR-14.9.40.4-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 14.9.40.4 GR5 (SORT) - "The alphanumeric collating sequence that applies to the
      *> comparison of key data items of class alphabetic and class alphanumeric, and the national
      *> collating sequence that applies to the comparison of key data items of class national, are
      *> each separately determined at the beginning of the execution of the SORT statement in the
      *> following order of precedence: a) First, the collating sequence established by the
      *> COLLATING SEQUENCE phrase ... The collating sequence associated with alphabet-name-1
      *> applies to key data items of class alphabetic and alphanumeric; the collating sequence
      *> associated with alphabet-name-2 applies to key data items of class national. b) Second,
      *> the collating sequences established as the program collating sequences."
      *>
      *> THIS FILE PINS GR5a - THE STATEMENT PHRASE - FOR A **FILE** SORT (Format 1). Before
      *> kb/Work PB678 the file sort carried ONE sequence and compared every key's RECORD-IMAGE
      *> BYTES under it, so a class-national key was doubly wrong:
      *>   1. its window was its CARRIER width (n) over an image whose basis is BYTES (2n for a
      *>      national position - 13.18.60.4 GR8, D-N1), so PIC N(1) keys all collapsed onto the
      *>      shared high byte U+0000 and compared EQUAL - a stable sort returning the RELEASE
      *>      order; and
      *>   2. what it did compare was weighed by the ALPHANUMERIC sequence.
      *>
      *> THE THREE ORDERS ARE DELIBERATELY ALL DIFFERENT so no leg can pass for the wrong reason:
      *> native is A < B < C; REV-AN ("CBA") is C < B < A; REV-NAT (N"BAC") is B < A < C. A leg
      *> answering with another leg's order is a visible failure.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB678SORTNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV-AN IS "CBA"
           ALPHABET REV-NAT FOR NATIONAL IS N"BAC".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb678sortnat.tmp".
           SELECT MF1 ASSIGN TO "pb678merge1.tmp".
           SELECT MF2 ASSIGN TO "pb678merge2.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SR.
      *> SNK is wrapped in a GROUP-USAGE NATIONAL group so LEG 8 can name the GROUP as the key
      *> without moving a byte: 13.18.29.4 GR2b makes SNG "an elementary data item of usage
      *> national ... PICTURE N(m)" over the same two bytes SNK occupies, so every other leg is
      *> byte-for-byte the program it was.
          05 SNG GROUP-USAGE NATIONAL.
             10 SNK PIC N(1).
          05 SAK PIC X(1).
          05 SP  PIC X(3).
       FD MF1.
       01 MR1.
          05 M1NK PIC N(1).
          05 M1AK PIC X(1).
          05 M1P  PIC X(3).
       FD MF2.
       01 MR2.
          05 M2NK PIC N(1).
          05 M2AK PIC X(1).
          05 M2P  PIC X(3).
       WORKING-STORAGE SECTION.
       01 DONE-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
      *> LEG 1 - no COLLATING phrase and no program collating sequence: GR5b leaves BOTH classes
      *> native. The national key orders by code point (D-N3): A < B < C.
           DISPLAY "L1 NATIVE-NAT-KEY".
           SORT SF ON ASCENDING KEY SNK
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
      *> LEG 2 - alphabet-name-1 ONLY. GR5a gives REV-AN to keys of class alphabetic and
      *> alphanumeric; a key of class NATIONAL is not one of those, so it stays on the (native)
      *> national program collating sequence: A < B < C, UNCHANGED FROM LEG 1.
           DISPLAY "L2 ALNUM-ALPHABET-ON-NAT-KEY".
           SORT SF ON ASCENDING KEY SNK
               COLLATING SEQUENCE IS REV-AN
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
      *> LEG 3 - THE CONTROL. The SAME alphabet-name-1 over an ALPHANUMERIC key: it DOES apply,
      *> C < B < A. Without this leg, LEG 2 would pass under a compiler that had simply stopped
      *> collating altogether.
           DISPLAY "L3 ALNUM-ALPHABET-ON-ALNUM-KEY".
           SORT SF ON ASCENDING KEY SAK
               COLLATING SEQUENCE IS REV-AN
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
      *> LEG 4 - alphabet-name-2 through the FOR NATIONAL form: REV-NAT applies to the national
      *> key, B < A < C.
           DISPLAY "L4 NAT-ALPHABET-ON-NAT-KEY".
           SORT SF ON ASCENDING KEY SNK
               COLLATING SEQUENCE FOR NATIONAL IS REV-NAT
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
      *> LEG 5 - BOTH sequences in ONE statement, each on its own class, with a duplicate national
      *> key so the minor alphanumeric key decides. National under REV-NAT: B(BA2) < A(AC1, AA4)
      *> < C(CB3); the two A-keyed records then order on SAK under REV-AN: "C"(AC1) < "A"(AA4).
      *> No two records are equal on BOTH keys, so GR4's undefined-order case never arises and the
      *> DUPLICATES phrase is not needed to make the expected order derivable.
           DISPLAY "L5 BOTH-SEQUENCES-ONE-STATEMENT".
           SORT SF ON ASCENDING KEY SNK ASCENDING KEY SAK
               COLLATING SEQUENCE FOR ALPHANUMERIC IS REV-AN
                                  FOR NATIONAL IS REV-NAT
               INPUT PROCEDURE IS FEED4
               OUTPUT PROCEDURE IS DRAIN.
      *> LEG 6 - the same two keys with NO phrase: both classes native. National A(AC1, AA4) <
      *> B(BA2) < C(CB3); the two A-keyed records order on SAK natively: "A"(AA4) < "C"(AC1).
           DISPLAY "L6 BOTH-NATIVE-TWO-KEYS".
           SORT SF ON ASCENDING KEY SNK ASCENDING KEY SAK
               INPUT PROCEDURE IS FEED4
               OUTPUT PROCEDURE IS DRAIN.
      *> LEG 7 - the SAME two bytes named as a national GROUP. 13.18.29.4 GR2b makes SNG an
      *> elementary national operand of PICTURE N(1), so it takes the NATIONAL sequence and its
      *> key window is the group's BYTE extent (2) decoded back to 1 national position - and it
      *> must give LEG 4's answer exactly. THE AGREEMENT IS THE REQUIREMENT: read as an ordinary
      *> group it would have been 2 UTF-16BE bytes under the ALPHANUMERIC sequence, which under
      *> REV-AN answers CB3 BA2 AC1 - the reverse.
           DISPLAY "L7 NAT-GROUP-KEY".
           SORT SF ON ASCENDING KEY SNG
               COLLATING SEQUENCE FOR ALPHANUMERIC IS REV-AN
                                  FOR NATIONAL IS REV-NAT
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
      *> LEG 8 - MERGE. 14.9.24.4 GR5 is SORT GR5 word for word ("The alphanumeric collating
      *> sequence that applies to the comparison of key data items of class alphabetic and class
      *> alphanumeric, and the national collating sequence that applies to the comparison of key
      *> data items of class national, are separately determined ..."), so MERGE needs its OWN
      *> evidence rather than SORT's: the two verbs share one binder and one runtime comparator,
      *> and that is exactly the claim a MERGE-free corpus could not check. Each USING file is
      *> pre-sorted IN THE SEQUENCE THE STATEMENT NAMES (GR6 - unordered input is undefined):
      *> under REV-NAT (N"BAC") B < A < C, so MF1 holds B then C and MF2 holds A alone. The merged
      *> order is B(MB1), A(MA2), C(MC1) - and under the ALPHANUMERIC weights that used to be
      *> applied to it, C would have led.
           DISPLAY "L8 MERGE-NAT-ALPHABET".
           PERFORM BUILD-MERGE-INPUTS.
           MERGE SF ON ASCENDING KEY SNK
               COLLATING SEQUENCE FOR NATIONAL IS REV-NAT
               USING MF1 MF2
               OUTPUT PROCEDURE IS DRAIN.
           GOBACK.
       BUILD-MERGE-INPUTS.
           OPEN OUTPUT MF1.
           MOVE N"B" TO M1NK. MOVE "x" TO M1AK. MOVE "MB1" TO M1P.
           WRITE MR1.
           MOVE N"C" TO M1NK. MOVE "x" TO M1AK. MOVE "MC1" TO M1P.
           WRITE MR1.
           CLOSE MF1.
           OPEN OUTPUT MF2.
           MOVE N"A" TO M2NK. MOVE "x" TO M2AK. MOVE "MA2" TO M2P.
           WRITE MR2.
           CLOSE MF2.
       FEED.
           MOVE N"A" TO SNK. MOVE "C" TO SAK. MOVE "AC1" TO SP.
           RELEASE SR.
           MOVE N"B" TO SNK. MOVE "A" TO SAK. MOVE "BA2" TO SP.
           RELEASE SR.
           MOVE N"C" TO SNK. MOVE "B" TO SAK. MOVE "CB3" TO SP.
           RELEASE SR.
       FEED4.
           MOVE N"A" TO SNK. MOVE "C" TO SAK. MOVE "AC1" TO SP.
           RELEASE SR.
           MOVE N"B" TO SNK. MOVE "A" TO SAK. MOVE "BA2" TO SP.
           RELEASE SR.
           MOVE N"C" TO SNK. MOVE "B" TO SAK. MOVE "CB3" TO SP.
           RELEASE SR.
           MOVE N"A" TO SNK. MOVE "A" TO SAK. MOVE "AA4" TO SP.
           RELEASE SR.
       DRAIN.
           MOVE "N" TO DONE-FLAG.
           PERFORM UNTIL DONE-FLAG = "Y"
               RETURN SF RECORD
                   AT END MOVE "Y" TO DONE-FLAG
                   NOT AT END DISPLAY "  " SP
               END-RETURN
           END-PERFORM.
END PROGRAM PB678SORTNAT.
*>--- test
*> id: pb5612_merge_file_open_fatal_by_edition
*> rules: [GR-14.9.24.4-7]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB5612, VCR row 7.133 (DialectBehavior.SortMergeStatementDisposesItsFatalConditions).
      *> 2023 -- §2023:14.6.13.1.3 GR2 (cite.py --check): "If the executed statement is a MERGE or SORT
      *> statement, then the rules for those statements apply."  The verb's rule here says the statement
      *> terminates, so after the declarative the run unit CONTINUES after the statement.
      *> 2014 and 2002 -- §2014:14.6.12.1.2 item 2 and §2002:14.5.12.1.2 GR2 (cite.py --check): "If execution of the
      *> declarative completes normally the execution of the run unit is terminated abnormally"; neither edition
      *> has an item for a MERGE or SORT statement, so the statement is not a special case.
      *> Per edition: .out is the 2023 output; .2014.out and .2002.out end at the declarative (the run unit is
      *> terminated abnormally; its stderr and exit status are not compared).
      *> The MERGE names M-A as a USING file while the program holds it open:
      *> §2023:14.9.24.4 GR7 (§2002:14.8.23.3 GR7 is the same rule; cite.py --check): "the EC-SORT-MERGE-FILE-OPEN
      *> exception condition is set to exist and the execution of the MERGE statement terminates".
      *> EC-SORT-MERGE-FILE-OPEN is Fatal (Table 13 / Table 14), and checking is on.
      *> Expected: "DECL EC-SORT-MERGE-FILE-OPEN" at every edition (the declarative runs first);
      *> "AFTER MERGE" only at 2023 (the statement's own rule, item 2).  A test that could fail: a
      *> compiler that applies the 2023 disposition below 2023 prints AFTER MERGE at 2002 and 2014.
      >>TURN EC-SORT-MERGE-FILE-OPEN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5612MFO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M-A ASSIGN TO "pb5612mfo-a.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT M-B ASSIGN TO "pb5612mfo-b.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT G-O ASSIGN TO "pb5612mfo-g.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT S2 ASSIGN TO "pb5612mfo-s.srt".
       DATA DIVISION.
       FILE SECTION.
       FD M-A.
       01 A-REC PIC X(3).
       FD M-B.
       01 B-REC PIC X(3).
       FD G-O.
       01 G-REC PIC X(3).
       SD S2.
       01 S2-REC PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-V SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-FILE-OPEN.
       D-V-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT M-A M-B.
           MOVE "AAA" TO A-REC. WRITE A-REC.
           MOVE "BBB" TO B-REC. WRITE B-REC.
           CLOSE M-A M-B.
           OPEN INPUT M-A.
           MERGE S2 ON ASCENDING KEY S2-REC
               USING M-A M-B GIVING G-O.
           DISPLAY "AFTER MERGE".
           GOBACK.
END PROGRAM PB5612MFO.
*>--- test
*> id: pb714_merge_using_sharing_read_only
*> rules: [GR-14.9.24.4-7, GR-14.9.24.4-12]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB714MRO.
      *> kb/Work PB714 — MERGE's two implicit OPENs carry the SHARING
      *> phrases their general rules name, exactly as SORT's do.  The
      *> emitter serves both verbs from one pair of methods, so this golden
      *> is what keeps the MERGE half from being an unexercised claim.
      *>
      *> ISO 14.9.24.4 GR7 a) (USING): "The processing of the file is
      *> initiated.  If the file-control entry for the file has a SHARING
      *> clause with the ALL phrase, the initiation is performed as if an
      *> OPEN statement with the INPUT phrase and the SHARING WITH READ ONLY
      *> phrase had been executed; otherwise, the initiation is performed as
      *> if an OPEN statement with the INPUT phrase and without a SHARING
      *> phrase is executed."
      *> ISO 14.9.24.4 GR12 a) (GIVING): "The processing of the file is
      *> initiated.  The initiation is performed as if an OPEN statement
      *> with the OUTPUT and SHARING WITH NO OTHER phrases had been
      *> executed."
      *>
      *> 9.1.13.1 and 12.4.5.8.4 GR1 are what make either refusal readable:
      *> the I-O status of the as-if OPEN is stored into the FILE STATUS
      *> item before the USE procedure GR7 a) / GR12 a) invoke runs.  Every
      *> status item is seeded "ZZ" so a status that was never stored would
      *> show as such.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
      *> LEG 1 — the USING arm.  FA declares the ALL phrase, so its implicit
      *> OPEN carries SHARING WITH READ ONLY; FA-OTH holds the same physical
      *> file open EXTEND, and Table 19 row "SHARING WITH READ ONLY / INPUT"
      *> x column "sharing with all other / extend I-O output" is
      *> Unsuccessful open => 9.1.13.9 item 1 => '61'.  '61' is nonfatal and
      *> the USE procedure completes normally, so the MERGE "continues
      *> processing as if the exception condition did not exist" (14.9.24.4
      *> GR7 a).  The as-if READ of the connector that did not open is then
      *> unsuccessful '47' (14.9.30.4 GR2) - FATAL, and with no MERGE rule of
      *> its own for a failed retrieval 9.1.13.1 transfers control "to the
      *> end of the statement that produced the fatal exception condition"
      *> (kb/Work PB993): FB is never read and FM-OUT is never created - its
      *> OPEN INPUT below answers '35', and the read-back loop, which stops
      *> on any unsuccessful status, counts 0.
           SELECT FA ASSIGN TO "pb714mroa.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FA-ST.
           SELECT FA-OTH ASSIGN TO "pb714mroa.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS FAO-ST.
           SELECT FB ASSIGN TO "pb714mrob.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FB-ST.
           SELECT FM-OUT ASSIGN TO "pb714mrom.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FM-ST.
      *> LEG 2 — the GIVING arm.  FG-OUT's physical file is held open INPUT
      *> by FG-OTH across the MERGE.  Every "Open request" row of Table 19
      *> whose open mode is OUTPUT is Unsuccessful open in all five columns
      *> — 9.1.13.9 1) e), "An attempt is made to open a physical file in
      *> the output mode and the physical file is currently open by another
      *> file connector" — so the implicit OPEN OUTPUT is refused '61'
      *> whatever sharing mode it carries.  What this leg pins is that the
      *> refusal is STORED: the USE procedure GR12 a) invokes sees '61' and
      *> not the seeded "ZZ".  '61' is nonfatal and the USE procedure
      *> completes normally, so the file "is processed as if the exception
      *> did not exist" (14.9.24.4 GR12 a); each as-if WRITE then fails '48'
      *> and, its USE procedure completing normally, "the MERGE continues
      *> execution" (GR12 b) - both records; the as-if CLOSE answers '42'.
           SELECT FC ASSIGN TO "pb714mroc.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FC-ST.
           SELECT FD-FILE ASSIGN TO "pb714mrod.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FD-ST.
           SELECT FG-OUT ASSIGN TO "pb714mrog.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FG-ST.
           SELECT FG-OTH ASSIGN TO "pb714mrog.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FGO-ST.
           SELECT MRG-FILE ASSIGN TO "pb714mros.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 FA-REC   PIC X(5).
       FD FA-OTH.
       01 FAO-REC  PIC X(5).
       FD FB.
       01 FB-REC   PIC X(5).
       FD FM-OUT.
       01 FM-REC   PIC X(5).
       FD FC.
       01 FC-REC   PIC X(5).
       FD FD-FILE.
       01 FD-REC   PIC X(5).
       FD FG-OUT.
       01 FG-REC   PIC X(5).
       FD FG-OTH.
       01 FGO-REC  PIC X(5).
       SD MRG-FILE.
       01 MRG-REC  PIC X(5).
       WORKING-STORAGE SECTION.
       01 FA-ST    PIC XX.
       01 FAO-ST   PIC XX.
       01 FB-ST    PIC XX.
       01 FM-ST    PIC XX.
       01 FC-ST    PIC XX.
       01 FD-ST    PIC XX.
       01 FG-ST    PIC XX.
       01 FGO-ST   PIC XX.
       01 N        PIC 9 VALUE 0.
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DA-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FA.
       DA-PARA.
           DISPLAY "M1-USE-FA=" FA-ST.
       DG-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FG-OUT.
       DG-PARA.
           DISPLAY "M2-USE-FG=" FG-ST.
       END DECLARATIVES.
       MAIN SECTION.
       SEED-LEG-1.
           MOVE "ZZ" TO FA-ST.
           OPEN OUTPUT FA-OTH.
           MOVE "AAAAA" TO FAO-REC.
           WRITE FAO-REC.
           MOVE "CCCCC" TO FAO-REC.
           WRITE FAO-REC.
           CLOSE FA-OTH.
           OPEN OUTPUT FB.
           MOVE "BBBBB" TO FB-REC.
           WRITE FB-REC.
           MOVE "DDDDD" TO FB-REC.
           WRITE FB-REC.
           CLOSE FB.
       MERGE-LEG-1.
           OPEN EXTEND FA-OTH.
           MERGE MRG-FILE ON ASCENDING KEY MRG-REC
               USING FA FB GIVING FM-OUT.
           CLOSE FA-OTH.
           MOVE 0 TO N.
           MOVE "N" TO EOF-FLAG.
           OPEN INPUT FM-OUT.
           DISPLAY "M1-OUT-OPEN=" FM-ST.
           PERFORM UNTIL EOF-FLAG = "Y" OR FM-ST NOT = "00"
               READ FM-OUT
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END ADD 1 TO N
                       DISPLAY "M1-REC=" FM-REC
               END-READ
           END-PERFORM.
           CLOSE FM-OUT.
           DISPLAY "M1-COUNT=" N " FA=" FA-ST.
       SEED-LEG-2.
           MOVE "ZZ" TO FG-ST.
           OPEN OUTPUT FC.
           MOVE "EEEEE" TO FC-REC.
           WRITE FC-REC.
           CLOSE FC.
           OPEN OUTPUT FD-FILE.
           MOVE "FFFFF" TO FD-REC.
           WRITE FD-REC.
           CLOSE FD-FILE.
           OPEN OUTPUT FG-OTH.
           MOVE "OLDIE" TO FGO-REC.
           WRITE FGO-REC.
           CLOSE FG-OTH.
       MERGE-LEG-2.
           OPEN INPUT FG-OTH.
           MERGE MRG-FILE ON ASCENDING KEY MRG-REC
               USING FC FD-FILE GIVING FG-OUT.
           CLOSE FG-OTH.
           DISPLAY "M2-FG=" FG-ST.
      *> 14.9.27.4 GR25 — an unsuccessful OPEN leaves the file "not
      *> affected", so the refused implicit OPEN OUTPUT truncated nothing
      *> and the pre-existing record is still there.
           MOVE 0 TO N.
           MOVE "N" TO EOF-FLAG.
           OPEN INPUT FG-OUT.
           PERFORM UNTIL EOF-FLAG = "Y"
               READ FG-OUT
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END ADD 1 TO N
                       DISPLAY "M2-REC=" FG-REC
               END-READ
           END-PERFORM.
           CLOSE FG-OUT.
           DISPLAY "M2-COUNT=" N.
           GOBACK.
END PROGRAM PB714MRO.
*>--- test
*> id: pb837_sort_implicit_io_status
*> rules: [GR-14.9.24.4-7, GR-14.9.40.4-9, GR-14.9.40.4-12, GR-14.9.40.4-15]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB837SRTIO.
      *> kb/Work PB837 - EACH implicit input-output operation of a
      *> SORT/MERGE transfer offers ITS OWN I-O status to the USE procedure.
      *>
      *> ISO 14.9.40.4 GR12 (SORT USING): a) "as if an OPEN statement",
      *> b) "Each record is obtained as if a READ statement with the NEXT
      *> phrase, the IGNORING LOCK phrase, and the AT END phrase had been
      *> executed", c) "as if a CLOSE statement without optional phrases",
      *> and the closing paragraph: "These implicit functions are performed
      *> such that any applicable USE procedures are executed".  14.9.24.4
      *> GR7 is the same rule for MERGE; 14.9.40.4 GR15 (GIVING) performs
      *> each record "as if a WRITE statement without any optional phrases".
      *> 14.9.49.4 GR6 runs the USE procedure "upon the unsuccessful
      *> execution of an input-output operation unless an AT END or INVALID
      *> KEY phrase takes precedence" - so three as-if statements that fail
      *> are three declarative invocations, each seeing its own status
      *> (9.1.13.1: the status is set "prior to the execution of ... any
      *> applicable exception processing statements").
      *>
      *> LEGS 1 AND 2 (USING, SORT then MERGE).  The input connector's
      *> file-control entry has SHARING WITH ALL OTHER, so the implicit
      *> OPEN carries SHARING WITH READ ONLY (GR12 a / GR7 a), and another
      *> connector holds the same physical file open EXTEND: Table 19 row
      *> "SHARING WITH READ ONLY / INPUT" x "sharing with all other /
      *> extend" is an unsuccessful open, 9.1.13.9 item 1 => '61'.  '61' is
      *> NONFATAL, so "the SORT statement continues as if the exception
      *> condition did not exist" (GR12 a; MERGE GR7 a continues after a
      *> USE procedure that completes normally).  The as-if READ then meets
      *> a connector that is not open: 14.9.30.4 GR2 - "the execution of
      *> the READ statement is unsuccessful and the I-O status value for
      *> file-name-1 is set to '47'" - which is not the at end condition,
      *> so the AT END phrase does not take precedence and the USE
      *> procedure runs.  '47' is FATAL (9.1.13.1), so the statement is
      *> terminated after that invocation (kb/Work PB993): SORT by GR12 b)
      *> "If a fatal exception condition exists ... the SORT is
      *> terminated", MERGE by 9.1.13.1's transfer "to the end of the
      *> statement that produced the fatal exception condition".  No as-if
      *> CLOSE, no OUTPUT PROCEDURE, and the MERGE never reads M-OK.
      *> EXPECTED per leg: 61, 47, then the status after is '47'.
      *>
      *> LEG 3 (GIVING).  The GIVING file is LINE SEQUENTIAL and the middle
      *> sorted record holds X"01", outside the line sequential character
      *> set (Annex A.1 item 115, docs/CONFORMANCE.md DOC-A.1-115: U+0020
      *> and above).  14.9.51.4 GR23: "the execution of the WRITE statement
      *> is unsuccessful and the I-O status ... is set to '71'" - one USE
      *> invocation with '71'.  '71' is not an attempt to write outside the
      *> file's boundaries (GR15's boundary paragraph closes the file), but
      *> it is FATAL (9.1.13.1: "any that begin with the digit 3, 4, or 7"),
      *> and SORT - unlike MERGE GR12 b) - has no rule that continues past
      *> a failed WRITE, so 9.1.13.1 transfers control to the end of the
      *> SORT (kb/Work PB993).  The as-if CLOSE is never executed, so the
      *> GIVING file is still open when the SORT ends (docs/CONFORMANCE.md,
      *> the PB993 determination): the program's own CLOSE succeeds.
      *> EXPECTED: one 71, the CLOSE '00', then the file reads back A only.
      *>
      *> Every invocation displays a running sequence number, so the ORDER
      *> is part of the expected output.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S-IN ASSIGN TO "pb837s1.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               FILE STATUS IS S-ST.
           SELECT S-OTH ASSIGN TO "pb837s1.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS SO-ST.
           SELECT M-IN ASSIGN TO "pb837m1.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               FILE STATUS IS M-ST.
           SELECT M-OTH ASSIGN TO "pb837m1.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS MO-ST.
           SELECT M-OK ASSIGN TO "pb837m2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS MK-ST.
           SELECT G-OUT ASSIGN TO "pb837g.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS G-ST.
           SELECT SRT-FILE ASSIGN TO "pb837s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD S-IN.
       01 S-REC    PIC X(3).
       FD S-OTH.
       01 SO-REC   PIC X(3).
       FD M-IN.
       01 M-REC    PIC X(3).
       FD M-OTH.
       01 MO-REC   PIC X(3).
       FD M-OK.
       01 MK-REC   PIC X(3).
       FD G-OUT.
       01 G-REC    PIC X(3).
       SD SRT-FILE.
       01 SRT-REC.
          05 SRT-KEY  PIC X.
          05 SRT-REST PIC X(2).
       WORKING-STORAGE SECTION.
       01 S-ST     PIC XX.
       01 SO-ST    PIC XX.
       01 M-ST     PIC XX.
       01 MO-ST    PIC XX.
       01 MK-ST    PIC XX.
       01 G-ST     PIC XX.
       01 SEQ      PIC 9 VALUE 0.
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DS-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON S-IN.
       DS-PARA.
           ADD 1 TO SEQ.
           DISPLAY "S-USE " SEQ "=" S-ST.
       DM-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON M-IN.
       DM-PARA.
           ADD 1 TO SEQ.
           DISPLAY "M-USE " SEQ "=" M-ST.
       DG-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON G-OUT.
       DG-PARA.
           ADD 1 TO SEQ.
           DISPLAY "G-USE " SEQ "=" G-ST.
       END DECLARATIVES.
       MAIN SECTION.
       SORT-LEG.
           OPEN OUTPUT S-OTH.
           MOVE "AAA" TO SO-REC.
           WRITE SO-REC.
           CLOSE S-OTH.
           OPEN EXTEND S-OTH.
           MOVE 0 TO SEQ.
           SORT SRT-FILE ON ASCENDING KEY SRT-KEY
               USING S-IN
               OUTPUT PROCEDURE IS DRAIN.
           CLOSE S-OTH.
           DISPLAY "S-AFTER=" S-ST.
       MERGE-LEG.
           OPEN OUTPUT M-OTH.
           MOVE "AAA" TO MO-REC.
           WRITE MO-REC.
           CLOSE M-OTH.
           OPEN OUTPUT M-OK.
           MOVE "KKK" TO MK-REC.
           WRITE MK-REC.
           CLOSE M-OK.
           OPEN EXTEND M-OTH.
           MOVE 0 TO SEQ.
           MERGE SRT-FILE ON ASCENDING KEY SRT-KEY
               USING M-IN M-OK
               OUTPUT PROCEDURE IS DRAIN.
           CLOSE M-OTH.
           DISPLAY "M-AFTER=" M-ST.
       GIVING-LEG.
           MOVE 0 TO SEQ.
           SORT SRT-FILE ON ASCENDING KEY SRT-KEY
               INPUT PROCEDURE IS FEED
               GIVING G-OUT.
           DISPLAY "G-AFTER=" G-ST.
           CLOSE G-OUT.
           DISPLAY "G-CLOSE=" G-ST.
           MOVE "N" TO EOF-FLAG.
           OPEN INPUT G-OUT.
           PERFORM UNTIL EOF-FLAG = "Y"
               READ G-OUT
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "G-REC=" G-REC
               END-READ
           END-PERFORM.
           CLOSE G-OUT.
           GOBACK.
       FEED-SECT SECTION.
       FEED.
           MOVE "CCC" TO SRT-REC.
           RELEASE SRT-REC.
           MOVE "B" TO SRT-KEY.
           MOVE X"0101" TO SRT-REST.
           RELEASE SRT-REC.
           MOVE "AAA" TO SRT-REC.
           RELEASE SRT-REC.
       DRAIN-SECT SECTION.
       DRAIN.
           MOVE "N" TO EOF-FLAG.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SRT-FILE
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "RET=" SRT-REC
               END-RETURN
           END-PERFORM.
END PROGRAM PB837SRTIO.
*>--- test
*> id: pb1141_merge_using_close_after_output_procedure
*> rules: [GR-14.9.24.4-9]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1141 - ISO 14.9.24.4 GR7 c): the as-if CLOSE of each USING
      *>   file "is not performed until after control passes the last
      *>   statement in the output procedure" when an output procedure is
      *>   specified.
      *> cite.py --check 14.9.24.4 "If an output procedure is specified,
      *>   this termination is not performed until after control passes
      *>   the last statement in the output procedure" -> OK  14.9.24.4 7)
      *> Derivation: the as-if READ of GR7 b) leaves each USING file's FILE
      *>   STATUS at the at end condition, 10, and (GR7 c) the CLOSE has
      *>   not happened while the output procedure runs: FA and FB read 10
      *>   after the last RETURN. After the MERGE both have been closed
      *>   successfully: 00. The merged records come out in key order:
      *>   A1 A2 B1 B2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1141.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "pb1141a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FA-ST.
           SELECT FB ASSIGN TO "pb1141b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FB-ST.
           SELECT MRG ASSIGN TO "pb1141m.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 FA-REC PIC X(2).
       FD FB.
       01 FB-REC PIC X(2).
       SD MRG.
       01 MRG-REC.
          05 MRG-K PIC X(2).
       WORKING-STORAGE SECTION.
       01 FA-ST PIC XX VALUE "ZZ".
       01 FB-ST PIC XX VALUE "ZZ".
       01 MORE PIC X VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN.
           OPEN OUTPUT FA
           MOVE "A1" TO FA-REC
           WRITE FA-REC
           MOVE "A2" TO FA-REC
           WRITE FA-REC
           CLOSE FA
           OPEN OUTPUT FB
           MOVE "B1" TO FB-REC
           WRITE FB-REC
           MOVE "B2" TO FB-REC
           WRITE FB-REC
           CLOSE FB
           MERGE MRG ON ASCENDING KEY MRG-K
               USING FA FB
               OUTPUT PROCEDURE IS COLLECT
           DISPLAY "AFTER FA=" FA-ST " FB=" FB-ST
           GOBACK.
       COLLECT SECTION.
       COLLECT-1.
           PERFORM UNTIL MORE = "N"
               RETURN MRG
                   AT END MOVE "N" TO MORE
                   NOT AT END DISPLAY "REC " MRG-K
               END-RETURN
           END-PERFORM
           DISPLAY "IN-OP FA=" FA-ST " FB=" FB-ST.
END PROGRAM PB1141.
*>--- test
*> id: pb1139-merge-in-declarative
*> rules: [SR-14.9.24.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1139 - A MERGE IN A DECLARATIVE PROCEDURE IS REFUSED.
      *>   cite.py --check 14.9.24.3 "A MERGE statement may appear anywhere in the procedure division except in
      *>     imperative-statement-1 of an exception-checking PERFORM statement, or in an output procedure of another
      *>     MERGE statement, or an input or output procedure of a file format SORT statement, or in a declarative
      *>     procedure." -> OK §2023:14.9.24.3 SR1
      *> The declarative half of the rule holds at every edition (Annex E.2 item 20 changed only the SORT/MERGE
      *> procedure half, at 2023).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139B.tmp".
           SELECT SW2 ASSIGN TO "PB1139Bs2.tmp".
           SELECT F1 ASSIGN TO "PB1139B1.dat".
           SELECT F2 ASSIGN TO "PB1139B2.dat".
           SELECT F3 ASSIGN TO "PB1139B3.dat".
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
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F3.
       D1P.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           STOP RUN.
*>--- test
*> id: pb1139-merge-in-exception-perform
*> rules: [SR-14.9.24.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1139 - A MERGE IN IMPERATIVE-STATEMENT-1 OF AN EXCEPTION-CHECKING PERFORM IS REFUSED.
      *>   cite.py --check 14.9.24.3 "A MERGE statement may appear anywhere in the procedure division except in
      *>     imperative-statement-1 of an exception-checking PERFORM statement, or in an output procedure of another
      *>     MERGE statement, or an input or output procedure of a file format SORT statement, or in a declarative
      *>     procedure." -> OK §2023:14.9.24.3 SR1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139L.tmp".
           SELECT SW2 ASSIGN TO "PB1139Ls2.tmp".
           SELECT F1 ASSIGN TO "PB1139L1.dat".
           SELECT F2 ASSIGN TO "PB1139L2.dat".
           SELECT F3 ASSIGN TO "PB1139L3.dat".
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
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           PERFORM
               MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3
           WHEN EC-ALL
               CONTINUE
           END-PERFORM
           STOP RUN.
*>--- test
*> id: pb1139-merge-in-sort-procedure
*> rules: [SR-14.9.24.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1139 - A MERGE IN A FILE SORT INPUT PROCEDURE IS A COBOL-2023 REMOVAL.
      *>   cite.py --check 14.9.24.3 "A MERGE statement may appear anywhere in the procedure division except in
      *>     imperative-statement-1 of an exception-checking PERFORM statement, or in an output procedure of another
      *>     MERGE statement, or an input or output procedure of a file format SORT statement, or in a declarative
      *>     procedure." -> OK §2023:14.9.24.3 SR1
      *> Annex E.2 item 20: the prior standard allowed it, 2023 prohibits it (COBOL1572). The 2014 acceptance is
      *> pinned by 2014/pb1139_merge_in_sort_procedure_allowed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139K.tmp".
           SELECT SW2 ASSIGN TO "PB1139Ks2.tmp".
           SELECT F1 ASSIGN TO "PB1139K1.dat".
           SELECT F2 ASSIGN TO "PB1139K2.dat".
           SELECT F3 ASSIGN TO "PB1139K3.dat".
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
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SK
               INPUT PROCEDURE IS LOADIT
               GIVING F3
           STOP RUN.
       LOADIT SECTION.
       L1.
           MERGE SW2 ASCENDING KEY SK2 USING F1 F2 GIVING F3.
