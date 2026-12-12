      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1_dns_a1_106_no_0x_io_status
      *> rules: [DOC-A.1-106]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:9.1.13.3 GR1 — I-O status 0x is Not provided (Annex A.1
      *> item 106): every successful statement, at the sites where an
      *> implementor-defined 0x could be reported, answers '00'.
      *>
      *> THE RULE. §2023:9.1.13.3 GR1: "I-O status = 0x. An implementor-
      *>   defined condition exists. The value of x is specified by the
      *>   implementor ... This condition shall not duplicate any
      *>   condition specified by another I-O status value."
      *>   OK  §2023:9.1.13.3 GR1  (Implementor-defined successful completion)
      *> Annex A.1 106): "I-O status 0x (value of x). This item is
      *>   optional."   OK  §2023:A.1 106)
      *>
      *> THE DOCUMENTED CHOICE, docs/CONFORMANCE.md DOC-A.1-106: "Not
      *>   provided. No input-output statement ever sets an I-O status
      *>   of '0' followed by a letter".
      *>
      *> DERIVATION. With no 0x condition defined, a successful
      *>   statement for which none of the standard's other successful
      *>   conditions holds can only report §2023:9.1.13.2 GR1: "I-O status =
      *>   00. The input-output statement is successfully executed and
      *>   no further information is available concerning the input-
      *>   output operation."  OK  §2023:9.1.13.2 GR1
      *>   Every statement below is chosen so that NO other §2023:9.1.13.2
      *>   value applies: 02 needs a duplicate alternate key (no file
      *>   here has one); 04 a record length outside the fixed
      *>   attributes (each file is read through its own description);
      *>   05 an OPTIONAL file that is absent (none is OPTIONAL);
      *>   06/09 a line sequential file (none); 07 NO REWIND / REEL /
      *>   UNIT / FOR REMOVAL (none written). They are the operations an
      *>   implementor would plausibly annotate with a 0x: an OPEN
      *>   OUTPUT that REPLACES an existing file (SQ-OPEN-OUT-2), an
      *>   OPEN EXTEND, a READ under OPEN I-O, a REWRITE, a START, a
      *>   DELETE, an UNLOCK, and every CLOSE, over all three
      *>   organizations. Each therefore answers 00, and the lines read
      *>   '<site>=00' throughout.
      *> UNLOCK. §2023:9.1.13.1 names UNLOCK among the eight statements
      *>   that set the I-O status. §2023:14.9.47.4 GR1: "The presence or
      *>   absence of any record locks does not affect the success of
      *>   the execution of the UNLOCK statement"  OK  §2023:14.9.47.4 GR1;
      *>   §2023:14.9.47.4 GR3: it "causes the value of the I-O status ... to
      *>   be updated"  OK  §2023:14.9.47.4 3). An UNLOCK with no lock held
      *>   is the successful-with-extra-information case 0x exists
      *>   for; no §2023:9.1.13.2 value 02-09 names UNLOCK, so it answers
      *>   00. The status is pre-set to "ZZ" so the line proves the
      *>   update happened: a stale 00 cannot fake it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DNS106.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "l1dns106q.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FSQ.
           SELECT RL ASSIGN TO "l1dns106r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS FSR.
           SELECT IX ASSIGN TO "l1dns106i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-K
               FILE STATUS IS FSI.
       DATA DIVISION.
       FILE SECTION.
       FD SQ.
       01 SQ-R PIC X(4).
       FD RL.
       01 RL-R PIC X(4).
       FD IX.
       01 IX-R.
          05 IX-K PIC X(2).
          05 IX-D PIC X(2).
       WORKING-STORAGE SECTION.
       01 FSQ PIC XX.
       01 FSR PIC XX.
       01 FSI PIC XX.
       01 RK  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
      *> SEQUENTIAL
           OPEN OUTPUT SQ
           DISPLAY "SQ-OPEN-OUT-1=" FSQ
           MOVE "AAAA" TO SQ-R
           WRITE SQ-R
           DISPLAY "SQ-WRITE-1=" FSQ
           CLOSE SQ
           DISPLAY "SQ-CLOSE-1=" FSQ
           OPEN OUTPUT SQ
           DISPLAY "SQ-OPEN-OUT-2=" FSQ
           MOVE "BBBB" TO SQ-R
           WRITE SQ-R
           DISPLAY "SQ-WRITE-2=" FSQ
           CLOSE SQ
           DISPLAY "SQ-CLOSE-2=" FSQ
           OPEN EXTEND SQ
           DISPLAY "SQ-OPEN-EXTEND=" FSQ
           MOVE "CCCC" TO SQ-R
           WRITE SQ-R
           DISPLAY "SQ-WRITE-3=" FSQ
           CLOSE SQ
           DISPLAY "SQ-CLOSE-3=" FSQ
           OPEN I-O SQ
           DISPLAY "SQ-OPEN-IO=" FSQ
           MOVE "ZZ" TO FSQ
           UNLOCK SQ
           DISPLAY "SQ-UNLOCK=" FSQ
           READ SQ
           DISPLAY "SQ-READ-IO=" FSQ
           MOVE "DDDD" TO SQ-R
           REWRITE SQ-R
           DISPLAY "SQ-REWRITE=" FSQ
           CLOSE SQ
           DISPLAY "SQ-CLOSE-4=" FSQ
           OPEN INPUT SQ
           DISPLAY "SQ-OPEN-IN=" FSQ
           READ SQ
           DISPLAY "SQ-READ-1=" FSQ
           READ SQ
           DISPLAY "SQ-READ-2=" FSQ
           CLOSE SQ
           DISPLAY "SQ-CLOSE-5=" FSQ
      *> RELATIVE
           OPEN OUTPUT RL
           DISPLAY "RL-OPEN-OUT=" FSR
           MOVE 1 TO RK
           MOVE "R1R1" TO RL-R
           WRITE RL-R
           DISPLAY "RL-WRITE-1=" FSR
           MOVE 2 TO RK
           MOVE "R2R2" TO RL-R
           WRITE RL-R
           DISPLAY "RL-WRITE-2=" FSR
           CLOSE RL
           DISPLAY "RL-CLOSE-1=" FSR
           OPEN I-O RL
           DISPLAY "RL-OPEN-IO=" FSR
           MOVE "ZZ" TO FSR
           UNLOCK RL RECORDS
           DISPLAY "RL-UNLOCK=" FSR
           MOVE 1 TO RK
           READ RL
           DISPLAY "RL-READ-RANDOM=" FSR
           MOVE "R1X1" TO RL-R
           REWRITE RL-R
           DISPLAY "RL-REWRITE=" FSR
           MOVE 2 TO RK
           START RL KEY IS EQUAL TO RK
           DISPLAY "RL-START=" FSR
           READ RL NEXT
           DISPLAY "RL-READ-NEXT=" FSR
           DELETE RL
           DISPLAY "RL-DELETE=" FSR
           CLOSE RL
           DISPLAY "RL-CLOSE-2=" FSR
      *> INDEXED
           OPEN OUTPUT IX
           DISPLAY "IX-OPEN-OUT=" FSI
           MOVE "K1" TO IX-K
           MOVE "d1" TO IX-D
           WRITE IX-R
           DISPLAY "IX-WRITE-1=" FSI
           MOVE "K2" TO IX-K
           MOVE "d2" TO IX-D
           WRITE IX-R
           DISPLAY "IX-WRITE-2=" FSI
           CLOSE IX
           DISPLAY "IX-CLOSE-1=" FSI
           OPEN I-O IX
           DISPLAY "IX-OPEN-IO=" FSI
           MOVE "ZZ" TO FSI
           UNLOCK IX
           DISPLAY "IX-UNLOCK=" FSI
           MOVE "K1" TO IX-K
           READ IX
           DISPLAY "IX-READ-RANDOM=" FSI
           MOVE "x1" TO IX-D
           REWRITE IX-R
           DISPLAY "IX-REWRITE=" FSI
           MOVE "K2" TO IX-K
           START IX KEY IS EQUAL TO IX-K
           DISPLAY "IX-START=" FSI
           READ IX NEXT
           DISPLAY "IX-READ-NEXT=" FSI
           DELETE IX
           DISPLAY "IX-DELETE=" FSI
           CLOSE IX
           DISPLAY "IX-CLOSE-2=" FSI
           GOBACK.
       END PROGRAM L1DNS106.
      *>--- test
      *> id: l1_dns_a1_196_sync_file_record_stream
      *> rules: [DOC-A.1-196]
      *> accept: [85, 2002, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.55.4 GR11 — records of a file are not synchronized
      *> (Annex A.1 item 196, Not provided): three odd-length records
      *> carrying a SYNCHRONIZED item are written with no slack.
      *>
      *> THE RULE. §2023:13.18.55.4 GR11: "Any rules for synchronization of
      *>   the records of a file, as this affects the synchronization of
      *>   elementary items, shall be specified by the implementor."
      *>   OK  §2023:13.18.55.4 GR11  (General rules)
      *> Annex A.1 196): "SYNCHRONIZED clause (how records of a file are
      *>   handled). This item is optional."   OK  §2023:A.1 196)
      *>
      *> THE DOCUMENTED CHOICE, docs/CONFORMANCE.md DOC-A.1-196: "Not
      *>   provided. WiseOwl COBOL has no rule for synchronizing the
      *>   records of a file: a record area is never aligned or padded
      *>   as a whole, and a SYNCHRONIZED elementary item in a record
      *>   sits at exactly the offset it would have without the clause
      *>   (item 195), so the record written to and read from the file
      *>   is byte-for-byte the record's own image."
      *>
      *> WHAT THIS ADDS to conformance:cases/13.18.55-SYNCHRONIZED/l1_sync_file_record (one
      *>   4-byte record, which no per-record padding to a 2- or 4-byte
      *>   boundary could disturb): THREE records of an ODD length, 5
      *>   bytes, so any rule that aligns or pads a record as a whole
      *>   (a slack byte after each record, or a record start on an even
      *>   boundary) moves records 2 and 3 of the synchronized
      *>   description FS away from where the unsynchronized description
      *>   FP looks for them. FS and FP name the SAME external file and
      *>   differ ONLY in the SYNCHRONIZED clause on the binary item.
      *>
      *> DERIVATION. Under the documented choice both descriptions put
      *>   A at byte 1, N at bytes 2-3, B at 4 and C at 5 (item 195: the
      *>   clause changes no offset), and nothing is written between or
      *>   after records. So each record written through FS is read back
      *>   through FP with the SAME field values -> REC1/REC2/REC3=YES
      *>   (both items are S9(4) COMP, one representation, so the
      *>   comparison depends only on byte PLACEMENT). -1234, 258 and
      *>   4660 give three different two-byte images, so a shifted read
      *>   cannot match by coincidence. After three 5-byte records there
      *>   is no next logical record, so the fourth READ takes AT END
      *>   (§2023:9.1.13.4 GR1a "NEXT was specified or implied and the end
      *>   of the physical file has been reached" OK) -> EOF4=YES;
      *>   trailing slack would surface as a fourth (partial) record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DNS196.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "l1dns196.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FP ASSIGN TO "l1dns196.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 RS.
          05 RS-A PIC X.
          05 RS-N PIC S9(4) COMP SYNCHRONIZED.
          05 RS-B PIC X.
          05 RS-C PIC X.
       FD FP.
       01 RP.
          05 RP-A PIC X.
          05 RP-N PIC S9(4) COMP.
          05 RP-B PIC X.
          05 RP-C PIC X.
       WORKING-STORAGE SECTION.
       01 WS-OK  PIC X(3).
       01 WS-EOF PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FS
           MOVE "a" TO RS-A
           MOVE -1234 TO RS-N
           MOVE "b" TO RS-B
           MOVE "c" TO RS-C
           WRITE RS
           MOVE "d" TO RS-A
           MOVE 258 TO RS-N
           MOVE "e" TO RS-B
           MOVE "f" TO RS-C
           WRITE RS
           MOVE "g" TO RS-A
           MOVE 4660 TO RS-N
           MOVE "h" TO RS-B
           MOVE "i" TO RS-C
           WRITE RS
           CLOSE FS
           OPEN INPUT FP
           MOVE "NO" TO WS-OK
           READ FP
               AT END MOVE "EOF" TO WS-OK
               NOT AT END
                   IF RP-A = "a" AND RP-N = -1234
                      AND RP-B = "b" AND RP-C = "c"
                       MOVE "YES" TO WS-OK
                   END-IF
           END-READ
           DISPLAY "REC1=" WS-OK
           MOVE "NO" TO WS-OK
           READ FP
               AT END MOVE "EOF" TO WS-OK
               NOT AT END
                   IF RP-A = "d" AND RP-N = 258
                      AND RP-B = "e" AND RP-C = "f"
                       MOVE "YES" TO WS-OK
                   END-IF
           END-READ
           DISPLAY "REC2=" WS-OK
           MOVE "NO" TO WS-OK
           READ FP
               AT END MOVE "EOF" TO WS-OK
               NOT AT END
                   IF RP-A = "g" AND RP-N = 4660
                      AND RP-B = "h" AND RP-C = "i"
                       MOVE "YES" TO WS-OK
                   END-IF
           END-READ
           DISPLAY "REC3=" WS-OK
           READ FP
               AT END MOVE "YES" TO WS-EOF
               NOT AT END MOVE "NO" TO WS-EOF
           END-READ
           DISPLAY "EOF4=" WS-EOF
           CLOSE FP
           EXIT PROGRAM.
       END PROGRAM L1DNS196.
      *>--- test
      *> id: l1c40_no_automatic_alignment
      *> rules: [DOC-A.1-7]
      *> accept: [85, 2002]
      *> portable: unverified
      *>---
      *> ISO §2023:8.5.1.6.4 GR2 — no automatic alignment, no FILLER
      *> A group of DISPLAY and BINARY items with NO SYNCHRONIZED
      *> clause is seen by REDEFINES and group MOVEs exactly packed.
      *>
      *> THE RULES.
      *> §2023:8.5.1.6.4 GR2: synchronization is accomplished "By
      *>   recognizing the appropriate natural boundaries and
      *>   organizing the data suitably without the use of the
      *>   SYNCHRONIZED clause." and "Each implementor who provides
      *>   for these special types of alignment shall describe the
      *>   effect of the implicit FILLER and the semantics of any
      *>   statement referencing these groups."
      *>   OK  §2023:8.5.1.6.4 GR2  (Item alignment for increased
      *>   object-code efficiency)  [both quotes]
      *> §2023:13.18.55.4 GR10: "An implementor may optionally specify
      *>   automatic alignment for any internal data representations"
      *>   OK  §2023:13.18.55.4 GR10  (General rules)
      *> Annex A.1 item 7 makes this alignment optional. The
      *>   documented choice, docs/CONFORMANCE.md DOC-A.1-7, is "Not
      *>   provided": every item sits immediately after its
      *>   predecessor with no implicit FILLER, "so no statement sees
      *>   a group differently because of alignment".
      *> Widths from DOC-A.1-205: BINARY of 5-9 digits = 4 bytes,
      *>   of 3-4 digits = 2 bytes.
      *> §2023:13.18.44.1: "The REDEFINES clause allows the same computer
      *>   storage area to be described by different data description
      *>   entries."
      *> §2023:14.9.25.4 GR4: a group move "is treated exactly as if it
      *>   were an alphanumeric to alphanumeric elementary move"
      *>   OK  §2023:14.9.25.4 GR4  (General rules)
      *> §2023:14.6.8.5: the data is "aligned at the leftmost character
      *>   position in the data item with space fill or truncation to
      *>   the right"
      *>   OK  §2023:14.6.8.5  (Receiving data items of categories
      *>   alphabetic, alphanumeric, ...)
      *>
      *> DERIVATION. G = GA X(1) @1, GB S9(9) BINARY (4) @2-5,
      *>   GC X(1) @6, GD S9(4) BINARY (2) @7-8, GE X(1) @9:
      *>   9 bytes, no FILLER. An implementor aligning each binary
      *>   item on its own width would put GB @5-8, GC @9, GD @11-12,
      *>   GE @13 (13 bytes), and every line below would change.
      *> HC=C HE=E -- H REDEFINES G as X(1)/X(4)/X(1)/X(2)/X(1):
      *>   HC is byte 6 = GC "C", HE is byte 9 = GE "E".
      *> R6=C R9=E -- MOVE G TO R (X(12)) places the 9 bytes
      *>   leftmost, so R(6:1) = "C" and R(9:1) = "E".
      *> TAIL=[   ] -- the group is 9 bytes, so R positions 10-12
      *>   are the space fill of §2023:14.6.8.5.
      *> GA=P GC=U GE=X -- MOVE "PQRSTUVWXYZ" TO G is an
      *>   alphanumeric move into the 9-byte group, truncated on the
      *>   right: byte 1 "P", byte 6 "U", byte 9 "X".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C40A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 GA PIC X VALUE "A".
          05 GB PIC S9(9) BINARY VALUE ZERO.
          05 GC PIC X VALUE "C".
          05 GD PIC S9(4) BINARY VALUE ZERO.
          05 GE PIC X VALUE "E".
       01 H REDEFINES G.
          05 HA PIC X.
          05 FILLER PIC X(4).
          05 HC PIC X.
          05 FILLER PIC X(2).
          05 HE PIC X.
       01 R PIC X(12).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "HC=" HC " HE=" HE
           MOVE G TO R
           DISPLAY "R6=" R(6:1) " R9=" R(9:1)
           DISPLAY "TAIL=[" R(10:3) "]"
           MOVE "PQRSTUVWXYZ" TO G
           DISPLAY "GA=" GA " GC=" GC " GE=" GE
           EXIT PROGRAM.
       END PROGRAM L1C40A.
      *>--- test
      *> id: l1c09_external_assign_consistency
      *> rules: [DOC-A.1-72]
      *> accept: [2023]
      *> files: [l1c09_external_assign_consistency_l1c09e1.cbl, l1c09_external_assign_consistency_l1c09e2.cbl, l1c09_external_assign_consistency_l1c09e3.cbl, l1c09_external_assign_consistency_l1c09e4.cbl, l1c09_external_assign_consistency_l1c09e5.cbl, l1c09_external_assign_consistency_l1c09e6.cbl, l1c09_external_assign_consistency_l1c09e7.cbl]
      *> portable: unverified
      *> main: yes
      *> build: [l1c09_external_assign_consistency_l1c09e1.cbl, l1c09_external_assign_consistency_l1c09e2.cbl, l1c09_external_assign_consistency_l1c09e3.cbl, l1c09_external_assign_consistency_l1c09e4.cbl, l1c09_external_assign_consistency_l1c09e5.cbl, l1c09_external_assign_consistency_l1c09e6.cbl, l1c09_external_assign_consistency_l1c09e7.cbl, "{self}"]
      *>---
      *> ISO §2023:12.4.5.3 GR1b / Annex A item 72 — the documented
      *> consistency rules for the ASSIGN clause of an external file.
      *> Rule: "A consistent specification for data-name-1,
      *> device-name-1, and literal-1 in the ASSIGN clause. The
      *> implementor shall specify the consistency rules for
      *> data-name-1, device-name-1, and literal-1."
      *> cite.py: OK  §2023:12.4.5.3 GR1b  (General rules)
      *> cite.py: OK  §2023:14.8.4.4   (Correspondence of external file
      *>          control entries) "For each external file connector,
      *>          the rules specified in 12.4.5, File control entry
      *>          General rule 1 apply."
      *> cite.py: OK  §2023:14.9.4.4 GR3  (General rules) CALL e): "If one of
      *>          the rules listed above is violated and checking for it
      *>          is enabled ... in both the activated program and
      *>          activating runtime element, that exception is set to
      *>          exist, the program call is not successful"
      *> The documented choice (docs/CONFORMANCE.md row DOC-A.1-72): the
      *> TO phrase is compared by the operand that names the file - a
      *> leading device class is dropped, a literal by its value, a
      *> device-name by its spelling, case ignored, item 71's host-path
      *> mapping NOT applied; USING data-name-1 is compared by spelling
      *> with qualifiers, case ignored, IN = OF.
      *> Main L1C09E: XA ASSIGN TO "xadat"; XU ASSIGN USING FNAME OF G.
      *> Each sub describes one of them; checking is on everywhere, so
      *> an inconsistency makes the CALL unsuccessful (ON EXCEPTION)
      *> with EXCEPTION-STATUS EC-EXTERNAL-FILE-MISMATCH:
      *>   E1 TO XADAT        device-name, same spelling -> OK
      *>   E2 TO "XADAT"      literal value, case ignored -> OK
      *>   E3 TO DISK "xadat" device class dropped      -> OK
      *>   E4 USING FNAME IN G  IN = OF                   -> OK
      *>   E5 TO "xadat.txt"  no host mapping first      -> MISMATCH
      *>   E6 TO "xbdat"      different file target      -> MISMATCH
      *>   E7 USING FNAME     qualifier differs          -> MISMATCH
      *> An OK sub runs (it DISPLAYs "Ek RAN"); a mismatching one never
      *> runs.
      *> Each called program is its own compilation unit (the build
      *> steps): within ONE compilation group the entries' disagreement
      *> is refused at compile time (COBOL6847, kb/Work PB5069), and
      *> EC-EXTERNAL-FILE-MISMATCH is the check between separately
      *> compiled runtime elements.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C09E.
       >>TURN EC-EXTERNAL-FILE-MISMATCH CHECKING ON
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XA ASSIGN TO "xadat".
           SELECT XU ASSIGN USING FNAME OF G.
       DATA DIVISION.
       FILE SECTION.
       FD XA IS EXTERNAL.
       01 XA-REC PIC X(10).
       FD XU IS EXTERNAL.
       01 XU-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 G.
          05 FNAME PIC X(20) VALUE "l1c09u.dat".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "L1C09E1"
               ON EXCEPTION
                   DISPLAY "E1 MISMATCH " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION
                   DISPLAY "E1 OK"
           END-CALL
           CALL "L1C09E2"
               ON EXCEPTION
                   DISPLAY "E2 MISMATCH " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION
                   DISPLAY "E2 OK"
           END-CALL
           CALL "L1C09E3"
               ON EXCEPTION
                   DISPLAY "E3 MISMATCH " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION
                   DISPLAY "E3 OK"
           END-CALL
           CALL "L1C09E4"
               ON EXCEPTION
                   DISPLAY "E4 MISMATCH " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION
                   DISPLAY "E4 OK"
           END-CALL
           CALL "L1C09E5"
               ON EXCEPTION
                   DISPLAY "E5 MISMATCH " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION
                   DISPLAY "E5 OK"
           END-CALL
           CALL "L1C09E6"
               ON EXCEPTION
                   DISPLAY "E6 MISMATCH " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION
                   DISPLAY "E6 OK"
           END-CALL
           CALL "L1C09E7"
               ON EXCEPTION
                   DISPLAY "E7 MISMATCH " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION
                   DISPLAY "E7 OK"
           END-CALL
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM L1C09E.
      *>--- test
      *> id: pb1531-ec-imp-suffix-turn
      *> rules: [DOC-A.1-99]
      *> portable: unverified
      *>---
      *> kb/Work PB1531 - the >>TURN form of the EC-IMP-suffix refusal.
      *> §2023:7.3.25.3 SR2: "Exception-name-1 shall be one of the exception
      *> names listed in 14.6.13.1, Exception conditions."
      *>   OK  §2023:7.3.25.3 SR2
      *> §2023:14.6.13.1.1 makes an EC-IMP-suffix name the IMPLEMENTOR's to
      *> define, and this implementation defines none (DOC-A.1-99), so
      *> no exception-name EC-IMP-WIBBLE is listed and the directive is
      *> refused with COBOL0711, positioned at the directive's line.
       >>TURN EC-IMP-WIBBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1531N2.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "HI"
           STOP RUN.
      *>--- test
      *> id: pb1531-ec-imp-suffix-use
      *> rules: [DOC-A.1-99]
      *> portable: unverified
      *>---
      *> kb/Work PB1531 - the USE AFTER EXCEPTION CONDITION form of the
      *> EC-IMP-suffix refusal. USE Format 3 (§2023:14.9.49.2) takes an
      *> exception-name, the term §2023:14.6.13.1.1 defines; an EC-IMP-suffix
      *> is the implementor's to define ("The implementor defines the
      *> action to be taken, the fatality, and when any of these
      *> exceptions are raised"), and this implementation defines none
      *> (docs/CONFORMANCE.md DOC-A.1-99), so the declarative names no
      *> exception-name and is refused with COBOL0711.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1531N3.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-X SECTION.
           USE AFTER EXCEPTION CONDITION EC-IMP-WIBBLE.
       D-X-P.
           DISPLAY "DECL".
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           DISPLAY "HI"
           STOP RUN.
