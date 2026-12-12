      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IX_4_5_4-7
      *> rules: [1985-GR-IX.4.5.4-7]
      *> accept: [85]
      *>---
      *> §1985:IX.4.5.4 GR7 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDINTO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO IDXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS KEY-A.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE
           LABEL RECORDS ARE STANDARD.
       01  REC-A.
           05 KEY-A  PIC X(4).
           05 DATA-A PIC X(6).
       01  REC-B.
           05 KEY-B  PIC X(4).
           05 DATA-B PIC 9(6).
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05 WS-KEY  PIC X(4).
           05 WS-DATA PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE.
           MOVE "0001" TO KEY-A.
           MOVE "ALPHA1" TO DATA-A.
           WRITE REC-A INVALID KEY DISPLAY "BAD WRITE".
           MOVE "0002" TO KEY-A.
           MOVE "BRAVO2" TO DATA-A.
           WRITE REC-A INVALID KEY DISPLAY "BAD WRITE".
           CLOSE IDX-FILE.
           OPEN INPUT IDX-FILE.
           READ IDX-FILE RECORD INTO WS-REC
               AT END DISPLAY "EOF".
           DISPLAY WS-REC.
           READ IDX-FILE RECORD INTO WS-REC
               AT END DISPLAY "EOF".
           DISPLAY WS-REC.
           CLOSE IDX-FILE.
           EXIT PROGRAM.
       END PROGRAM RDINTO.
      *>--- test
      *> id: pb5352-read-into-indexed-cites-1985
      *> rules: [1985-GR-IX.4.5.4-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5352: the refusal names the rule of the indexed
      *> module, §1985:IX.4.5.4 GR7, which words the INTO rule as the
      *> sequential module does: "describe a group item or an
      *> elementary alphanumeric item". F has two records and F-NUM
      *> is numeric: COBOL1994, citing GR7 of the indexed module.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5352I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5352I.DAT"
               ORGANIZATION IS INDEXED ACCESS IS RANDOM
               RECORD KEY IS F-K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05 F-K PIC X(6).
       01  F-NUM PIC 9(6).
       WORKING-STORAGE SECTION.
       01  WS-RECV PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT F.
           READ F INTO WS-RECV INVALID KEY CONTINUE END-READ.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: g85_f16_06
      *> rules: [1985-GR-IX.4.5.4-8]
      *> accept: [85]
      *>---
      *> §1985:IX.4.5.4 GR8 - READ ... INTO on an indexed file is the
      *> READ without INTO followed by a MOVE of the current record
      *> to identifier-1. Legs:
      *>  L1  the subscript of WE (IX-SEQ) lies in the record, and is
      *>      evaluated after the record is read: A0013LONGDAT (SEQ 3)
      *>      goes to WE (3), not WE (1) set before the READ. The
      *>      record is in both the record area and WE (3).
      *>  L2  RECORD IS VARYING: the sender is the current record, its
      *>      size from the RECORD clause (6, §1985:VII.3.8.4 GR12a),
      *>      and the implied move is a group move, filled without
      *>      regard to the receiver's items (§1985:VI.6.19.4 GR5):
      *>      the edited
      *>      receiver XXBXXBXX gets B0021X and two spaces, unedited
      *>      (an elementary move would insert the B positions).
      *>  L3  the READ is at end (10): the implied MOVE does not occur
      *>      and WN keeps UNCHANGED.
      *>  L4  a random READ of an absent key is an invalid key (23):
      *>      again no implied MOVE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1606.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "g85f1606.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF
           LABEL RECORDS ARE STANDARD
           RECORD IS VARYING IN SIZE FROM 6 TO 12 CHARACTERS
               DEPENDING ON RLEN.
       01  IXREC.
           05 IX-KEY           PIC X(4).
           05 IX-SEQ           PIC 9.
           05 IX-REST          PIC X(7).
       WORKING-STORAGE SECTION.
       01  FS                  PIC XX.
       01  RLEN                PIC 99.
       01  WT.
           05 WE               PIC X(12) OCCURS 3 TIMES.
       01  WED                 PIC XXBXXBXX.
       01  WN                  PIC X(10).
       01  RLEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-LOGIC SECTION.
       M-LOAD.
           OPEN OUTPUT IXF.
           MOVE "A0013LONGDAT" TO IXREC.
           MOVE 12 TO RLEN.
           WRITE IXREC INVALID KEY DISPLAY "W1 IK " FS.
           MOVE "B0021X" TO IXREC.
           MOVE 6 TO RLEN.
           WRITE IXREC INVALID KEY DISPLAY "W2 IK " FS.
           CLOSE IXF.
       M-L1.
           OPEN INPUT IXF.
           MOVE ALL "." TO WT.
           MOVE 1 TO IX-SEQ.
           READ IXF NEXT RECORD INTO WE (IX-SEQ)
               AT END DISPLAY "L1 AT END"
           END-READ.
           MOVE RLEN TO RLEN-E
           DISPLAY "L1 " FS " " RLEN-E " " IXREC.
           DISPLAY "L1 WT " WT.
       M-L2.
           MOVE ALL "." TO WED.
           READ IXF NEXT RECORD INTO WED
               AT END DISPLAY "L2 AT END"
           END-READ.
           MOVE RLEN TO RLEN-E
           DISPLAY "L2 " FS " " RLEN-E " [" WED "]".
       M-L3.
           MOVE "UNCHANGED" TO WN.
           READ IXF NEXT RECORD INTO WN
               AT END DISPLAY "L3 AT END " FS
           END-READ.
           DISPLAY "L3 [" WN "]".
       M-L4.
           MOVE "Z999" TO IX-KEY.
           READ IXF RECORD INTO WN
               INVALID KEY DISPLAY "L4 INVALID KEY " FS
           END-READ.
           DISPLAY "L4 [" WN "]".
           CLOSE IXF.
           EXIT PROGRAM.
       END PROGRAM G85F1606.
      *>--- test
      *> id: 1985-SR-IX_4_5_3-1
      *> rules: [1985-SR-IX.4.5.3-1]
      *> portable: unverified
      *>---
      *> §1985:IX.4.5.3 SR1 (THE READ STATEMENT). A refusal: the rule
      *> forbids line 22 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6827 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDINTO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO DISK
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           LABEL RECORDS ARE STANDARD.
       01  IREC.
           05  IKEY  PIC X(4).
           05  IDATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WREC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT IFILE.
           READ IFILE RECORD INTO IREC
               AT END DISPLAY "EOF".
           CLOSE IFILE.
           STOP RUN.
      *>--- test
      *> id: pb5979-read-key-qualified-operand-printed-as-written-85
      *> rules: [1985-SR-IX.4.5.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5979. A refusal at 85. §1985:IX.4.5.3 SR2 (cite.py:
      *> OK): "Data-name-1 must be the name of a data item specified as
      *> a record key associated with file-name-1" (the READ KEY IS
      *> phrase). KA OF IREC1 is the record key of IF1, not of IF2, so
      *> READ IF2 KEY IS KA OF IREC1 is refused. The refusal names the
      *> operand as the programmer wrote it, 'KA OF IREC1' with its
      *> words apart, never the run-together 'KAOFIREC1' that a parse
      *> node's token text prints. A compiler whose refusal prints
      *> the glued text, or that accepts the READ, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5979D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "p5979d1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS KA OF IREC1.
           SELECT IF2 ASSIGN TO "p5979d2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS KB OF IREC2.
       DATA DIVISION.
       FILE SECTION.
       FD IF1.
       01 IREC1.
          05 KA PIC X(4).
       FD IF2.
       01 IREC2.
          05 KB PIC X(4).
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       P-1.
           OPEN INPUT IF2
           READ IF2 KEY IS KA OF IREC1 INVALID KEY CONTINUE
           END-READ
           STOP RUN.
      *>--- test
      *> id: pb5883-read-key-qualified-85
      *> rules: [1985-SR-IX.4.5.3-2, 1985-SR-IX.4.5.3-3]
      *> accept: [85]
      *>---
      *> kb/Work PB5883, the control. "Data-name-1 may be qualified"
      *> (§1985:IX.4.5.3 SR3), and IX-KEY OF IX-REC is the data item
      *> specified as the record key (SR2), so the READ is accepted.
      *> Records AAAA/ONE and BBBB/TWO are written; the READ by the
      *> key BBBB makes that record available (§1985:IX.4.5.4 GR17),
      *> so the program prints R1 TWO. The leg fails if the qualified
      *> operand is refused or the read finds another record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5883Q.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb5883q.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(4).
          05 IX-DATA PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF.
           MOVE "AAAA" TO IX-KEY. MOVE "ONE" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W1".
           MOVE "BBBB" TO IX-KEY. MOVE "TWO" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W2".
           CLOSE IXF.
           OPEN INPUT IXF.
           MOVE "BBBB" TO IX-KEY.
           READ IXF KEY IS IX-KEY OF IX-REC
               INVALID KEY DISPLAY "INV-1"
               NOT INVALID KEY DISPLAY "R1 " IX-DATA
           END-READ.
           CLOSE IXF.
           EXIT PROGRAM.
       END PROGRAM PB5883Q.
      *>--- test
      *> id: pb5883-read-key-subscripted-85
      *> rules: [1985-SR-IX.4.5.3-2, 1985-SR-IX.4.5.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5883. "Data-name-1 may be qualified" (§1985:IX.4.5.3
      *> SR3) and nothing more, and "Each table element reference must
      *> be subscripted" (§1985:IV.4.3.8.2.3 SR4), so a table element is
      *> never data-name-1 and never "a data item specified as a record
      *> key" (SR2), though IX-T lies at the prime key's positions in a
      *> second record of the file. WiseOwl refuses the READ with
      *> COBOL2024; a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5883S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb5883s.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(4).
          05 IX-DATA PIC X(5).
       01 IX-REC2.
          05 IX-T PIC X(4) OCCURS 2 TIMES.
          05 FILLER  PIC X(1).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT IXF.
           MOVE "BBBB" TO IX-T (1).
           READ IXF KEY IS IX-T (1)
               INVALID KEY DISPLAY "INV-1"
               NOT INVALID KEY DISPLAY "R1 " IX-DATA
           END-READ.
           CLOSE IXF.
           STOP RUN.
      *>--- test
      *> id: g85_f21_05
      *> rules: [1985-SR-IX.4.5.3-3, 1985-SR-IX.4.5.3-4, 1985-SR-IX.4.5.3-6, 1985-GR-IX.4.5.4-19]
      *> accept: [85]
      *>---
      *> One indexed file, G85F2105.DAT (prime key cols 1-2, alternate
      *> key cols 3-5), under three file-names, one per access mode,
      *> opened one at a time. WS-DUP repeats the key names of IXR-REC,
      *> so those names must be qualified to be unique.
      *> §1985:IX.4.5.3 SR4 - "Format 1 must be used for all files in
      *> sequential access mode": IXS is read only with format 1 (AT
      *> END), S1..S4, in prime key order, then the at end condition.
      *> §1985:IX.4.5.3 SR6 - "Format 2 is used for files in random
      *> access mode or for files in dynamic access mode when records
      *> are to be retrieved randomly": IXR (random) and IXD (dynamic)
      *> are read with format 2 (RA, RP, RQ, D1).
      *> §1985:IX.4.5.3 SR3 - "Data-name-1 may be qualified": RA and RQ
      *> name the alternate key as KEY IS IXR-ALT OF IXR-REC; GR15
      *> makes it the key of reference, so RA finds the record whose
      *> alternate key is YYY (K2 BBB) and RQ finds none (status 23).
      *> §1985:IX.4.5.4 GR19 - "The END-READ phrase delimits the scope
      *> of the READ statement": the DISPLAY after END-READ in each IF
      *> is outside the READ. RA succeeds; without the delimiting its
      *> DISPLAY would belong to INVALID KEY and not run. RQ fails;
      *> without the delimiting its DISPLAY would belong to NOT INVALID
      *> KEY and not run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2105.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXS ASSIGN TO "G85F2105.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IXS-KEY
               ALTERNATE RECORD KEY IS IXS-ALT
               FILE STATUS IS WS-STAT.
           SELECT IXR ASSIGN TO "G85F2105.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IXR-KEY OF IXR-REC
               ALTERNATE RECORD KEY IS IXR-ALT OF IXR-REC
               FILE STATUS IS WS-STAT.
           SELECT IXD ASSIGN TO "G85F2105.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IXD-KEY
               ALTERNATE RECORD KEY IS IXD-ALT
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IXS
           LABEL RECORDS ARE STANDARD.
       01  IXS-REC.
           05  IXS-KEY  PIC X(2).
           05  IXS-ALT  PIC X(3).
           05  IXS-DATA PIC X(3).
       FD  IXR
           LABEL RECORDS ARE STANDARD.
       01  IXR-REC.
           05  IXR-KEY  PIC X(2).
           05  IXR-ALT  PIC X(3).
           05  IXR-DATA PIC X(3).
       FD  IXD
           LABEL RECORDS ARE STANDARD.
       01  IXD-REC.
           05  IXD-KEY  PIC X(2).
           05  IXD-ALT  PIC X(3).
           05  IXD-DATA PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-FLAG PIC 9 VALUE 1.
       01  WS-DUP.
           05  IXR-KEY  PIC X(2) VALUE "ZZ".
           05  IXR-ALT  PIC X(3) VALUE "ZZZ".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IXS.
           MOVE "K1ZZZAAA" TO IXS-REC.
           WRITE IXS-REC INVALID KEY DISPLAY "W1 INVALID".
           MOVE "K2YYYBBB" TO IXS-REC.
           WRITE IXS-REC INVALID KEY DISPLAY "W2 INVALID".
           MOVE "K3XXXCCC" TO IXS-REC.
           WRITE IXS-REC INVALID KEY DISPLAY "W3 INVALID".
           CLOSE IXS.
           OPEN INPUT IXS.
           READ IXS NEXT RECORD AT END DISPLAY "S1 AT END".
           DISPLAY "S1 " IXS-KEY " " IXS-DATA " " WS-STAT.
           READ IXS RECORD AT END DISPLAY "S2 AT END".
           DISPLAY "S2 " IXS-KEY " " IXS-DATA " " WS-STAT.
           READ IXS AT END DISPLAY "S3 AT END".
           DISPLAY "S3 " IXS-KEY " " IXS-DATA " " WS-STAT.
           READ IXS AT END DISPLAY "S4 AT END " WS-STAT.
           CLOSE IXS.
           OPEN INPUT IXR.
           MOVE "YYY" TO IXR-ALT OF IXR-REC.
           IF WS-FLAG = 1
               READ IXR RECORD KEY IS IXR-ALT OF IXR-REC
                   INVALID KEY DISPLAY "RA INVALID " WS-STAT
               END-READ
               DISPLAY "RA " IXR-KEY OF IXR-REC " " IXR-DATA " "
                   WS-STAT
           END-IF.
           MOVE "K3" TO IXR-KEY OF IXR-REC.
           READ IXR
               INVALID KEY DISPLAY "RP INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "RP " IXR-ALT OF IXR-REC " "
                   IXR-DATA
           END-READ.
           MOVE "QQQ" TO IXR-ALT OF IXR-REC.
           IF WS-FLAG = 1
               READ IXR KEY IS IXR-ALT OF IXR-REC
                   INVALID KEY DISPLAY "RQ INVALID " WS-STAT
                   NOT INVALID KEY DISPLAY "RQ FOUND"
               END-READ
               DISPLAY "AFTER END-READ RQ"
           END-IF.
           CLOSE IXR.
           OPEN INPUT IXD.
           MOVE "K1" TO IXD-KEY.
           READ IXD RECORD
               INVALID KEY DISPLAY "D1 INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "D1 " IXD-ALT " " IXD-DATA
           END-READ.
           CLOSE IXD.
           DISPLAY "WS-DUP " WS-DUP.
           EXIT PROGRAM.
       END PROGRAM G85F2105.
      *>--- test
      *> id: 1985-SR-IX_4_5_3-4
      *> rules: [1985-SR-IX.4.5.3-4]
      *> portable: unverified
      *>---
      *> §1985:IX.4.5.3 SR4 (THE READ STATEMENT). A refusal: the rule
      *> forbids line 25 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1720 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO IDXF
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IDX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IDX-REC.
           05  IDX-KEY  PIC X(4).
           05  IDX-DATA PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE.
           MOVE "0001" TO IDX-KEY.
           MOVE "HELLO" TO IDX-DATA.
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IDX-FILE.
           OPEN INPUT IDX-FILE.
           READ IDX-FILE INVALID KEY
               DISPLAY "NO RECORD".
           CLOSE IDX-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IX_4_5_3-5
      *> rules: [1985-SR-IX.4.5.3-5]
      *> portable: unverified
      *>---
      *> §1985:IX.4.5.3 SR5 (THE READ STATEMENT). A refusal: "The NEXT
      *> phrase must be specified for files in dynamic access mode, when
      *> records are to be retrieved sequentially." The AT END phrase is
      *> printed in format 1 of the 1985 READ only (the sequential
      *> retrieval), so the READ of IFILE on line 46 writes AT END for a
      *> dynamic-access file and omits NEXT: WiseOwl refuses it at 85 with
      *> COBOL7144 there. A compiler that reads the later editions' implied
      *> NEXT (§2023:14.9.30.3 SR9) and accepts it fails.
      *> (kb/Work PB5102)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1985IX453N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "IFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           LABEL RECORDS ARE STANDARD.
       01  IREC.
           05  IKEY  PIC X(3).
           05  IDATA PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE.
           MOVE "001" TO IKEY.
           MOVE "ALPHA" TO IDATA.
           WRITE IREC INVALID KEY DISPLAY "BADW1".
           MOVE "002" TO IKEY.
           MOVE "BRAVO" TO IDATA.
           WRITE IREC INVALID KEY DISPLAY "BADW2".
           CLOSE IFILE.
           OPEN INPUT IFILE.
           MOVE "001" TO IKEY.
           READ IFILE INVALID KEY DISPLAY "NOKEY".
           DISPLAY IDATA.
           READ IFILE RECORD AT END DISPLAY "EOF".
           DISPLAY IDATA.
           CLOSE IFILE.
           STOP RUN.
      *>--- test
      *> id: pb5525-indexed-not-at-end-85
      *> rules: [1985-SR-IX.4.5.3-5]
      *> portable: unverified
      *>---
      *> §1985:IX.4.5.3 SR5 (THE READ STATEMENT). A refusal: "The NEXT
      *> phrase must be specified for files in dynamic access mode, when
      *> records are to be retrieved sequentially." The 1985 READ prints
      *> NOT AT END, like AT END, in format 1 only (the sequential
      *> retrieval; format 2 carries INVALID KEY), so the READ of IFILE
      *> on line 50 writes NOT AT END alone for a dynamic-access file and
      *> omits NEXT: WiseOwl refuses it at 85 with COBOL7144 there. Its AT
      *> END twin is 1985-SR-IX_4_5_3-5; a compiler that tested only AT
      *> END (or read the later editions' implied NEXT, §2023:14.9.30.3
      *> SR9) accepts this one and fails. The USE procedure keeps the READ
      *> clear of the rule that it write AT END or INVALID KEY without one,
      *> so COBOL7144 is its one refusal. (kb/Work PB5525)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5525IDXNAE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "PB5525IN"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           LABEL RECORDS ARE STANDARD.
       01  IREC.
           05  IKEY  PIC X(3).
           05  IDATA PIC X(5).
       PROCEDURE DIVISION.
       DECLARATIVES.
       FILE-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IFILE.
       FILE-ERR-PARA.
           DISPLAY "FILE ERROR".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT IFILE.
           MOVE "001" TO IKEY.
           MOVE "ALPHA" TO IDATA.
           WRITE IREC INVALID KEY DISPLAY "BADW1".
           CLOSE IFILE.
           OPEN INPUT IFILE.
           READ IFILE RECORD
               NOT AT END DISPLAY IDATA.
           CLOSE IFILE.
           STOP RUN.
      *>--- test
      *> id: g85_f21_10
      *> rules: [1985-SR-IX.4.5.3-6]
      *> portable: unverified
      *>---
      *> §1985:IX.4.5.3 SR6 - "Format 2 is used for files in random
      *> access mode". A refusal: FX is an indexed file in random access
      *> mode and the READ at line 35 is format 1 (NEXT, AT END), which
      *> the rule excludes; WiseOwl refuses it at 85 with COBOL1720
      *> there, and a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2110.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "G85F2110.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS FX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  FX
           LABEL RECORDS ARE STANDARD.
       01  FX-REC.
           05  FX-KEY  PIC X(2).
           05  FX-DATA PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT FX.
           READ FX NEXT RECORD
               AT END DISPLAY "AT END"
           END-READ.
           CLOSE FX.
           STOP RUN.
