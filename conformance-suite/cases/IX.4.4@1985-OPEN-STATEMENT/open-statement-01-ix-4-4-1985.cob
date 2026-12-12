      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IX_4_4_2
      *> rules: [1985-FMT-IX.4.4.2]
      *> accept: [85]
      *>---
      *> §1985:IX.4.4.2 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXF
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "0001" TO IX-KEY.
           MOVE "ALPHA" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           DISPLAY "STATUS " WS-STAT.
           READ IX-FILE AT END DISPLAY "EOF".
           DISPLAY IX-KEY " " IX-DATA.
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           DISPLAY "STATUS " WS-STAT.
           CLOSE IX-FILE.
           EXIT PROGRAM.
       END PROGRAM OPENT.
      *>--- test
      *> id: 1985-GR-IX_4_4_4-1
      *> rules: [1985-GR-IX.4.4.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.4.4 GR1 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENIX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXDATA
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY.
           SELECT OPTIONAL OPT-FILE ASSIGN TO IXOPT
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS OPT-KEY.
           SELECT NO-FILE ASSIGN TO IXNONE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS NO-KEY
               FILE STATUS IS NO-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05  IX-KEY   PIC X(4).
           05  IX-DATA  PIC X(6).
       FD  OPT-FILE
           LABEL RECORDS ARE STANDARD.
       01  OPT-REC.
           05  OPT-KEY  PIC X(4).
           05  OPT-DATA PIC X(6).
       FD  NO-FILE
           LABEL RECORDS ARE STANDARD.
       01  NO-REC.
           05  NO-KEY   PIC X(4).
           05  NO-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  NO-STAT      PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NO-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NO-FILE.
       NO-PARA.
           DISPLAY "UNSUCCESSFUL " NO-STAT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "0001" TO IX-KEY.
           MOVE "RECORD" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE
               AT END DISPLAY "NO RECORDS"
               NOT AT END DISPLAY "RECORD FOUND".
           CLOSE IX-FILE.
           OPEN OUTPUT IX-FILE.
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE
               AT END DISPLAY "NO RECORDS"
               NOT AT END DISPLAY "RECORD FOUND".
           CLOSE IX-FILE.
           OPEN INPUT OPT-FILE.
           READ OPT-FILE
               AT END DISPLAY "OPTIONAL AT END"
               NOT AT END DISPLAY "OPTIONAL RECORD".
           CLOSE OPT-FILE.
           OPEN INPUT NO-FILE.
           EXIT PROGRAM.
       END PROGRAM OPENIX.
      *>--- test
      *> id: 1985-GR-IX_4_4_4-1-use-85
      *> rules: [1985-GR-IX.4.4.4-1]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:IX.4.4.4 GR1: "The successful execution of an OPEN
      *> statement determines the availability of the file and results
      *> in the file being in an open mode." §1985:IX.1.3.4 p3: "any
      *> that begin with the digit 3 or 4" Table 1: an available file
      *> opens normally for input (a record is found, an empty file is
      *> at end), an absent OPTIONAL file opens normally and its first
      *> READ is at end, and an absent file that is not OPTIONAL makes
      *> the OPEN unsuccessful (status 35). A use-ends-run test
      *> (kb/Work PB6888): the one critical status is shown inside the
      *> USE procedure, which ends the run unit with STOP RUN, so what
      *> the implementor does after a critical status (§1985:IX.1.3.4)
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688811.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXDATA
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY.
           SELECT OPTIONAL OPT-FILE ASSIGN TO IXOPT
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS OPT-KEY.
           SELECT NO-FILE ASSIGN TO IXNONE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS NO-KEY
               FILE STATUS IS NO-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05  IX-KEY   PIC X(4).
           05  IX-DATA  PIC X(6).
       FD  OPT-FILE
           LABEL RECORDS ARE STANDARD.
       01  OPT-REC.
           05  OPT-KEY  PIC X(4).
           05  OPT-DATA PIC X(6).
       FD  NO-FILE
           LABEL RECORDS ARE STANDARD.
       01  NO-REC.
           05  NO-KEY   PIC X(4).
           05  NO-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  NO-STAT      PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NO-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NO-FILE.
       NO-PARA.
           DISPLAY "UNSUCCESSFUL " NO-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "0001" TO IX-KEY.
           MOVE "RECORD" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE
               AT END DISPLAY "NO RECORDS"
               NOT AT END DISPLAY "RECORD FOUND".
           CLOSE IX-FILE.
           OPEN OUTPUT IX-FILE.
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE
               AT END DISPLAY "NO RECORDS"
               NOT AT END DISPLAY "RECORD FOUND".
           CLOSE IX-FILE.
           OPEN INPUT OPT-FILE.
           READ OPT-FILE
               AT END DISPLAY "OPTIONAL AT END"
               NOT AT END DISPLAY "OPTIONAL RECORD".
           CLOSE OPT-FILE.
           OPEN INPUT NO-FILE.
           STOP RUN.
      *>--- test
      *> id: g85_bf24_12
      *> rules: [1985-GR-IX.4.4.4-10]
      *> accept: [85]
      *>---
      *> §1985:IX.4.4.4 GR10 - "When files are opened with the INPUT or
      *> I-O phrase, the file position indicator is set to the
      *> characters that have the lowest ordinal position in the
      *> collating sequence associated with the file, and the prime
      *> record key is established as the key of reference."
      *> Records written K005 (alt A), K003 (alt C), K007 (alt B):
      *> dynamic access, any order (§1985:IX.4.9.4 GR15), so "first
      *> written" (K005) and "lowest prime key" (K003) differ, and the
      *> alternate order (A B C = K005 K007 K003) differs from the
      *> prime order (K003 K005 K007).
      *>   OPEN INPUT, READ NEXT: X1=K003 (lowest prime key).
      *>   START on the alternate key =B makes it the key of reference
      *>   (§1985:IX.4.7.4 GR10): X2=K007, X3=K003 (alternate order).
      *>   CLOSE, OPEN INPUT: X4=K003, X5=K005 - prime order, so the
      *>   OPEN re-established the PRIME key (under the alternate key
      *>   the walk would start K005, K007).
      *>   CLOSE, OPEN I-O: X6=K003 - the I-O phrase does the same.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2412.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "g85bf2412.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY
               ALTERNATE RECORD KEY IS X-ALT
               FILE STATUS IS ST-X.
       DATA DIVISION.
       FILE SECTION.
       FD  FX.
       01  X-REC.
           05 X-KEY PIC X(4).
           05 X-ALT PIC X(1).
           05 X-VAL PIC X(3).
       WORKING-STORAGE SECTION.
       01  ST-X PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FX.
           MOVE "K005AV05" TO X-REC.
           WRITE X-REC INVALID KEY DISPLAY "W1-INVALID".
           MOVE "K003CV03" TO X-REC.
           WRITE X-REC INVALID KEY DISPLAY "W2-INVALID".
           MOVE "K007BV07" TO X-REC.
           WRITE X-REC INVALID KEY DISPLAY "W3-INVALID".
           CLOSE FX.
           OPEN INPUT FX.
           READ FX NEXT RECORD AT END DISPLAY "EOF-EARLY".
           DISPLAY "X1=" X-KEY.
           MOVE "B" TO X-ALT.
           START FX KEY IS EQUAL TO X-ALT
               INVALID KEY DISPLAY "START-INVALID".
           DISPLAY "XSTART=" ST-X.
           READ FX NEXT RECORD AT END DISPLAY "EOF-EARLY".
           DISPLAY "X2=" X-KEY.
           READ FX NEXT RECORD AT END DISPLAY "EOF-EARLY".
           DISPLAY "X3=" X-KEY.
           CLOSE FX.
           OPEN INPUT FX.
           READ FX NEXT RECORD AT END DISPLAY "EOF-EARLY".
           DISPLAY "X4=" X-KEY.
           READ FX NEXT RECORD AT END DISPLAY "EOF-EARLY".
           DISPLAY "X5=" X-KEY.
           CLOSE FX.
           OPEN I-O FX.
           READ FX NEXT RECORD AT END DISPLAY "EOF-EARLY".
           DISPLAY "X6=" X-KEY.
           CLOSE FX.
           EXIT PROGRAM.
       END PROGRAM G85BF2412.
      *>--- test
      *> id: g85_bf21_06
      *> rules: [1985-GR-IX.4.4.4-11]
      *> accept: [85]
      *>---
      *> §1985:IX.4.4.4 GR11 - OPEN EXTEND positions an indexed file
      *> immediately after its last logical record, the CURRENTLY
      *> EXISTING record with the highest prime key value. Keys 10, 20
      *> and 30 are written and 30 is deleted, so the last logical
      *> record is 20. In extend mode a WRITE whose key is not greater
      *> than that record's key is an invalid key (§1985:IX.4.9.4 GR14
      *> and GR17a, status 21): key 15 is refused, key 25 (below the
      *> deleted 30) is accepted. Positioning after the highest key ever
      *> written refuses 25; positioning at the start accepts 15.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2106.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-F ASSIGN TO "BF2106.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-F.
       01  IX-REC.
           05  IX-KEY           PIC XX.
           05  IX-DATA          PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-FS                PIC XX.
       01  WS-EOF               PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-F.
           MOVE "10" TO IX-KEY.
           MOVE "TEN" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W10 INVALID".
           MOVE "20" TO IX-KEY.
           MOVE "TWENTY" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W20 INVALID".
           MOVE "30" TO IX-KEY.
           MOVE "THIRTY" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W30 INVALID".
           CLOSE IDX-F.
           OPEN I-O IDX-F.
           READ IDX-F AT END DISPLAY "R1 END".
           READ IDX-F AT END DISPLAY "R2 END".
           READ IDX-F AT END DISPLAY "R3 END".
           DISPLAY "DELETE " IX-KEY.
           DELETE IDX-F.
           DISPLAY "DELETE STATUS " WS-FS.
           CLOSE IDX-F.
           OPEN EXTEND IDX-F.
           DISPLAY "EXTEND STATUS " WS-FS.
           MOVE "15" TO IX-KEY.
           MOVE "FIFTN" TO IX-DATA.
           WRITE IX-REC
               INVALID KEY DISPLAY "W15 INVALID " WS-FS
               NOT INVALID KEY DISPLAY "W15 WRITTEN " WS-FS
           END-WRITE.
           MOVE "25" TO IX-KEY.
           MOVE "TWT5" TO IX-DATA.
           WRITE IX-REC
               INVALID KEY DISPLAY "W25 INVALID " WS-FS
               NOT INVALID KEY DISPLAY "W25 WRITTEN " WS-FS
           END-WRITE.
           CLOSE IDX-F.
           OPEN INPUT IDX-F.
           PERFORM READ-F UNTIL WS-EOF = "Y".
           CLOSE IDX-F.
           EXIT PROGRAM.
       READ-F.
           READ IDX-F
               AT END
                   MOVE "Y" TO WS-EOF
                   DISPLAY "END"
               NOT AT END
                   DISPLAY "REC " IX-KEY " [" IX-DATA "]"
           END-READ.
       END PROGRAM G85BF2106.
      *>--- test
      *> id: 1985-GR-IX_4_4_4-12
      *> rules: [1985-GR-IX.4.4.4-12]
      *> accept: [85]
      *>---
      *> §1985:IX.4.4.4 GR12 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTIDX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO IDXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           LABEL RECORDS ARE STANDARD.
       01  IREC.
           05  IKEY  PIC X(3).
           05  IDATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE.
           MOVE "001" TO IKEY.
           MOVE "FIRST" TO IDATA.
           WRITE IREC INVALID KEY DISPLAY "BAD WRITE 1".
           CLOSE IFILE.
           OPEN EXTEND IFILE.
           MOVE "002" TO IKEY.
           MOVE "SECND" TO IDATA.
           WRITE IREC INVALID KEY DISPLAY "BAD WRITE 2".
           CLOSE IFILE.
           OPEN INPUT IFILE.
           PERFORM READ-PARA UNTIL EOF-FLAG = "Y".
           CLOSE IFILE.
           EXIT PROGRAM.
       READ-PARA.
           READ IFILE AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N" DISPLAY IREC.
       END PROGRAM EXTIDX.
      *>--- test
      *> id: g85_f19_04
      *> rules: [1985-GR-IX.4.4.4-13, 1985-GR-IX.4.4.4-15, 1985-GR-IX.4.4.4-17]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:IX.4.4.4 GR13 - OPEN I-O places the indexed file NI in
      *> the open mode for both input and output: in dynamic access it
      *> WRITEs keys K3 and K1, READs K3 by key and REWRITEs it; a
      *> later OPEN INPUT reads K1 then K3 (with the rewritten data) in
      *> ascending key order.
      *> §1985:IX.4.4.4 GR15 - NE and NI are OPTIONAL and absent: OPEN
      *> EXTEND NE and OPEN I-O NI each create the file (status 05,
      *> §1985:IX.1.3.4) as if by OPEN OUTPUT then CLOSE, so the first
      *> READ NEXT on NI meets the end of an empty file (10).
      *> NU: OPEN OUTPUT re-creates a file that held O1 and the file
      *> "contains no data records" (the next READ is at end).
      *> §1985:IX.4.4.4 GR17 - OPEN EXTEND NE I-O NI and OPEN INPUT
      *> NE NI give each file its own mode and status, as separate
      *> OPENs would; OPEN INPUT NX NY on two absent non-optional
      *> files fails NX FIRST (status 35), so NX's USE procedure, which
      *> ends the run, is the only one entered. A reversed order would
      *> print USE NY instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1904.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL NE ASSIGN TO "F1904E"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS NE-K
               FILE STATUS IS NE-S.
           SELECT OPTIONAL NI ASSIGN TO "F1904I"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS NI-K
               FILE STATUS IS NI-S.
           SELECT NU ASSIGN TO "F1904O"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS NU-K
               FILE STATUS IS NU-S.
           SELECT NX ASSIGN TO "F1904X"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS NX-K
               FILE STATUS IS NX-S.
           SELECT NY ASSIGN TO "F1904Y"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS NY-K
               FILE STATUS IS NY-S.
       DATA DIVISION.
       FILE SECTION.
       FD  NE
           LABEL RECORDS ARE STANDARD.
       01  NE-R.
           05  NE-K PIC X(2).
           05  NE-D PIC X(2).
       FD  NI
           LABEL RECORDS ARE STANDARD.
       01  NI-R.
           05  NI-K PIC X(2).
           05  NI-D PIC X(2).
       FD  NU
           LABEL RECORDS ARE STANDARD.
       01  NU-R.
           05  NU-K PIC X(2).
           05  NU-D PIC X(2).
       FD  NX
           LABEL RECORDS ARE STANDARD.
       01  NX-R.
           05  NX-K PIC X(2).
           05  NX-D PIC X(2).
       FD  NY
           LABEL RECORDS ARE STANDARD.
       01  NY-R.
           05  NY-K PIC X(2).
           05  NY-D PIC X(2).
       WORKING-STORAGE SECTION.
       01  NE-S PIC XX VALUE "99".
       01  NI-S PIC XX VALUE "99".
       01  NU-S PIC XX VALUE "99".
       01  NX-S PIC XX VALUE "99".
       01  NY-S PIC XX VALUE "99".
       PROCEDURE DIVISION.
       DECLARATIVES.
       NX-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NX.
       NX-ERR-P.
           DISPLAY "USE NX " NX-S.
           STOP RUN.
       NY-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NY.
       NY-ERR-P.
           DISPLAY "USE NY " NY-S.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           OPEN EXTEND NE I-O NI.
           DISPLAY "OPEN EXTEND I-O " NE-S " " NI-S.
           MOVE "E1E1" TO NE-R.
           WRITE NE-R INVALID KEY DISPLAY "NE WRITE INVALID".
           READ NI NEXT RECORD AT END DISPLAY "NI AT END " NI-S.
           MOVE "K3D3" TO NI-R.
           WRITE NI-R INVALID KEY DISPLAY "NI WRITE K3 INVALID".
           MOVE "K1D1" TO NI-R.
           WRITE NI-R INVALID KEY DISPLAY "NI WRITE K1 INVALID".
           MOVE SPACES TO NI-R.
           MOVE "K3" TO NI-K.
           READ NI INVALID KEY DISPLAY "NI READ K3 INVALID".
           DISPLAY "NI READ " NI-R " " NI-S.
           MOVE "DX" TO NI-D.
           REWRITE NI-R INVALID KEY DISPLAY "NI REWRITE INVALID".
           DISPLAY "NI REWRITE " NI-S.
           CLOSE NE NI.
           OPEN INPUT NE NI.
           DISPLAY "OPEN INPUT " NE-S " " NI-S.
           READ NE AT END DISPLAY "NE AT END".
           DISPLAY "NE " NE-R.
           READ NE AT END DISPLAY "NE AT END " NE-S.
           READ NI NEXT RECORD AT END DISPLAY "NI AT END".
           DISPLAY "NI " NI-R.
           READ NI NEXT RECORD AT END DISPLAY "NI AT END".
           DISPLAY "NI " NI-R.
           READ NI NEXT RECORD AT END DISPLAY "NI AT END " NI-S.
           CLOSE NE NI.
           OPEN OUTPUT NU.
           DISPLAY "NU OUTPUT " NU-S.
           MOVE "O1O1" TO NU-R.
           WRITE NU-R INVALID KEY DISPLAY "NU WRITE INVALID".
           CLOSE NU.
           OPEN OUTPUT NU.
           DISPLAY "NU OUTPUT " NU-S.
           CLOSE NU.
           OPEN INPUT NU.
           DISPLAY "NU INPUT " NU-S.
           READ NU AT END DISPLAY "NU AT END " NU-S.
           CLOSE NU.
           OPEN INPUT NX NY.
           DISPLAY "NOT REACHED".
           STOP RUN.
