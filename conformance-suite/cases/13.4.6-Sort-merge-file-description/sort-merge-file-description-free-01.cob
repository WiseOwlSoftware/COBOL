*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb2533-sd-reserved-word-clause
*> rules: [FMT-13.4.6.2]
*> portable: unverified
*>---
      *> kb/Work PB2533 - a RESERVED word written in the CLOSED ISO 13.4.6.2 general format is refused BY
      *> NAME, exactly as an ordinary word run is (pb829-sd-unrecognized-clause).  The format prints
      *>   SD file-name-1 [ record-clause ] .
      *>   (cite.py --check 13.4.6.2 "[ record-clause ] ." -> OK, General format)
      *> and the GLOBAL clause may be specified only in the entries 13.18.27.3 SR1 lists, one of which is
      *> "A file description entry" (cite.py --check 13.18.27.3 "A file description entry" -> OK, 1) d)) -
      *> an SD is not one.  The compiler always refused this program, but with a bare parse error
      *> ("COBOL0307: unexpected 'GLOBAL'. A period may be missing ..."): the error production that names a
      *> closed format's residue begins at an IDENTIFIER, so a reserved word never entered it.  The parser's
      *> error strategy now reads the same ClosedFormats row the post-parse refusal reads and reports
      *> COBOL1970 naming the format.  Refused at every edition: GLOBAL is reserved from COBOL-85 on and
      *> the format is closed in every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2533SD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb2533sd.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SF GLOBAL.
       01 SREC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb1277-sd-varying-national-above-max
*> rules: [GR-13.4.6.4-1]
*> portable: unverified
*>---
      *> kb/Work PB1277 -- ISO 13.18.43.3 SR4 (FORMAT 2): "Record descriptions for the
      *> file shall describe neither records that contain a lesser number of bytes
      *> than that specified by integer-2 nor records that contain a greater number
      *> of bytes than that specified by integer-3", and for a sort-merge file
      *> description entry 13.4.6.4 GR1: "The number of characters is specified in
      *> terms of bytes". S-REC is PIC N(5) = 10 bytes (two per national position,
      *> determination D-N1), greater than integer-3 = 5. Until PB1277 the size was
      *> counted in character positions (5) and this program compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1277N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb1277n2.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  S RECORD IS VARYING IN SIZE FROM 1 TO 5 CHARACTERS.
       01  S-REC PIC N(5).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb1277_record_size_in_bytes
*> rules: [GR-13.4.6.4-1, GR-13.18.43.4-1, GR-13.18.43.4-3, GR-13.18.43.4-4, GR-13.18.43.4-5, GR-13.18.43.4-8, GR-13.18.43.4-9, 2002-GR-13.16.41.3-1, 2002-GR-13.16.41.3-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1277 -- a record's size is counted in BYTES, never in character
      *> positions. Until PB1277 the minimum and maximum record sizes were summed
      *> from the carrier's character positions, so a national position (two bytes,
      *> determination D-N1) counted once, and the minimum re-summed each USAGE BIT
      *> leaf as a byte of its own: legal source was refused (FN, SN below), a
      *> national file accepted records half its size (FV), and the bit record had
      *> minimum 2 over maximum 1, so no WRITE of it could succeed (FB).
      *>
      *> RULES (each run through scripts/spec/cite.py --check) --
      *>   13.18.43.4 GR3  "the number of bytes required to store the logical record,
      *>                   regardless of the types of characters used".
      *>   13.18.43.4 GR4  "the record size includes the entire byte in which that
      *>                   data item ends".
      *>   13.18.43.4 GR8, GR9, GR10 -- the unstated minimum and maximum are "the
      *>                   least" / "the greatest number of bytes described for a
      *>                   record in that file".
      *>   13.18.43.4 GR14 a) a record to be written outside [integer-2, integer-3]
      *>                   makes the WRITE unsuccessful: I-O status 44 (9.1.13.7 4)).
      *>   13.4.6.4 GR1    "The number of characters is specified in terms of bytes"
      *>                   -- the same rule for a sort-merge file description entry.
      *>
      *> DERIVATION --
      *>   FN   RN = PIC X(10) + PIC N(5) = 10 + 10 = 20 bytes, inside FROM 16 TO 40
      *>        (13.18.43.3 SR4), so the program compiles; WRITE RN: FN=00.
      *>   FV   RV = PIC N(10) = 20 bytes; no FROM/TO, so min = max = 20 (GR9/GR10).
      *>        L=12 is below 20: FV12=44. L=20: FV20=00.
      *>   FB   RB = two PIC 1(3) USAGE BIT items = 6 bits, so 1 byte (GR4); min =
      *>        max = 1. LB=1: FB1=00. LB=2 is above 1: FB2=44.
      *>   FA   FA-X (15 bytes) and FA-N (PIC N(10) = 20 bytes) are implicit
      *>        redefinitions of the same area (13.18.33.4 GR3), whose implied
      *>        Format 1 size is the LARGEST record, 20 bytes (13.18.43.4 GR5 a).
      *>        FA-N written, then read back over N"ZZZZZZZZZZ": the whole record
      *>        is made available, FA=00 FA-N=[ABCDEFGHIJ]. (Measured in character
      *>        positions FA-X looked larger, 15 > 10, and the READ went through
      *>        its 15-byte view: FA-N=[ABCDEFGZZZ].)
      *>   SN   SNR = PIC N(3) + PIC N(1) = 8 bytes, inside FROM 6 TO 8, and the
      *>        key NK (6 bytes) lies within the first 6 bytes (14.9.40.3 SR6 g),
      *>        so the program compiles; two records released, both returned:
      *>        SORTED=2. The output procedure is RET-SN THRU RET-SN-EXIT, so
      *>        its AT END GO TO stays in it and reaches the return mechanism
      *>        after RET-SN-EXIT (14.9.40.4 GR14), which resumes after the
      *>        SORT. (Named RET-SN alone, that GO TO would leave the procedure
      *>        for the last paragraph, and running past it is the implicit
      *>        GOBACK, kb/Work PB3511: SORTED= would never be displayed.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1277RB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FN ASSIGN TO "pb1277rb1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT FV ASSIGN TO "pb1277rb2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT FB ASSIGN TO "pb1277rb3.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT FA ASSIGN TO "pb1277rb5.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT SN ASSIGN TO "pb1277rb4.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  FN RECORD IS VARYING IN SIZE FROM 16 TO 40 CHARACTERS.
       01  RN.
           05 RN-A PIC X(10).
           05 RN-C PIC N(5).
       FD  FV RECORD IS VARYING IN SIZE DEPENDING ON L.
       01  RV PIC N(10).
       FD  FB RECORD IS VARYING IN SIZE DEPENDING ON LB.
       01  RB.
           05 RB-1 PIC 1(3) USAGE BIT.
           05 RB-2 PIC 1(3) USAGE BIT.
       FD  FA.
       01  FA-X PIC X(15).
       01  FA-N PIC N(10).
       SD  SN RECORD IS VARYING IN SIZE FROM 6 TO 8 CHARACTERS.
       01  SNR.
           05 NK PIC N(3).
           05 NT PIC N(1).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  L PIC 99.
       01  LB PIC 99.
       01  N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FN
           MOVE "ABCDEFGHIJ" TO RN-A
           MOVE N"KLMNO" TO RN-C
           WRITE RN
           DISPLAY "FN=" FS
           CLOSE FN
           OPEN OUTPUT FV
           MOVE N"ABCDEFGHIJ" TO RV
           MOVE 12 TO L
           WRITE RV
           DISPLAY "FV12=" FS
           MOVE 20 TO L
           WRITE RV
           DISPLAY "FV20=" FS
           CLOSE FV
           OPEN OUTPUT FB
           MOVE B"101" TO RB-1
           MOVE B"010" TO RB-2
           MOVE 1 TO LB
           WRITE RB
           DISPLAY "FB1=" FS
           MOVE 2 TO LB
           WRITE RB
           DISPLAY "FB2=" FS
           CLOSE FB
           OPEN OUTPUT FA
           MOVE N"ABCDEFGHIJ" TO FA-N
           WRITE FA-N
           CLOSE FA
           OPEN INPUT FA
           MOVE N"ZZZZZZZZZZ" TO FA-N
           READ FA
           DISPLAY "FA=" FS " FA-N=[" FA-N "]"
           CLOSE FA
           SORT SN ON ASCENDING KEY NK
               INPUT PROCEDURE IS REL-SN
               OUTPUT PROCEDURE IS RET-SN THRU RET-SN-EXIT
           DISPLAY "SORTED=" N
           GOBACK.
       REL-SN.
           MOVE N"B" TO NT
           MOVE N"BBB" TO NK
           RELEASE SNR
           MOVE N"AAA" TO NK
           RELEASE SNR.
       RET-SN.
           RETURN SN AT END GO TO RET-SN-EXIT END-RETURN
           ADD 1 TO N
           GO TO RET-SN.
       RET-SN-EXIT.
           EXIT.
END PROGRAM PB1277RB.
*>--- test
*> id: pb345-sd-no-record
*> rules: [SR-13.4.6.3-2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 §2023:13.4.6.3 syntax rule 2: "One or more record description entries
*> shall be associated with the sort-merge file description entry."
*> The sort-merge arm never had §2023:13.4.5.3 SR3's permission -- that is a FORMATS 1 AND 2
*> rule of the FILE description entry -- and §2023:14.9.40.3 SR6a says why: "The data items
*> identified by key data-names shall be described in records associated with file-name-1."
*> Until kb/Work PB345 the ONLY diagnostic this program drew was the compiler's own
*> deferral warning, "SORT 'S1' without an SD record - not implemented" (COBOL1756),
*> followed by a run-unit abort -- the compiler apologising for the source's error.
*> kb/Work PB345 -> COBOL1837.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB345N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "pb345n4.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  S1 RECORD CONTAINS 10 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  W PIC X(10).
       PROCEDURE DIVISION.
           SORT S1 ON ASCENDING KEY W
               INPUT PROCEDURE IS P1
               OUTPUT PROCEDURE IS P2.
           STOP RUN.
       P1.
           MOVE "AAAA" TO W.
       P2.
           DISPLAY "UNREACHABLE".
*>--- test
*> id: pb140-close-sd
*> rules: [SR-13.4.6.3-3, SR-14.9.10.3-3, FMT-14.9.6.2]
*> portable: unverified
*>---
      *> ISO 13.4.6.3 SR3: a sort-merge file-name shall not be specified in
      *> an input-output statement - CLOSE included (kb/Work PB140: it
      *> previously ran against an unregistered connector, fail-open '00').
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB140N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "s.dat".
       DATA DIVISION.
       FILE SECTION.
       SD S.
       01 SREC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           CLOSE S
           STOP RUN.
*>--- test
*> id: pb1291-sd-record-advancing
*> rules: [SR-13.4.6.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1291 - ISO 13.4.6.3 SR4: "A record description entry associated with file-name-1 shall not
      *> be specified in an input-output statement other than following the word FROM or the word INTO."
      *> cite.py: OK 13.4.6.3 4). SRT-N belongs to a record of the SD SRT and is the WRITE's ADVANCING count;
      *> the rule used to be asked only of the record-name slot, so this compiled clean and advanced by
      *> whatever the sort record area held.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1031GPB1291NEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT1 ASSIGN TO "w1031gpb1291n.dat".
           SELECT SRT ASSIGN TO "w1031gpb1291ns.dat".
       DATA DIVISION.
       FILE SECTION.
       FD OUT1.
       01 OUT-REC PIC X(4).
       SD SRT.
       01 SRT-REC.
          05 SRT-N PIC 9(2).
          05 SRT-D PIC X(2).
       PROCEDURE DIVISION.
           OPEN OUTPUT OUT1.
           MOVE "WXYZ" TO OUT-REC.
           WRITE OUT-REC AFTER ADVANCING SRT-N LINES.
           CLOSE OUT1.
           DISPLAY "DONE".
           STOP RUN.
