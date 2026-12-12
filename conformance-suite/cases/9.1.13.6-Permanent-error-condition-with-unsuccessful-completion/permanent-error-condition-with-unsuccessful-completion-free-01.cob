*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb324_assign_using_dynamic
*> rules: [GR-9.1.13.6-2, SR-12.4.5.2-6, SR-12.4.5.2-7, GR-12.4.5.3-3, GR-12.4.5.3-4, GR-14.9.27.4-26, DOC-A.1-10, DOC-A.1-73]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:14.9.27.4 GR26 -> §2023:12.4.5.3 GR3/GR4 - ASSIGN ... USING (dynamic file assignment, §2023:9.1.21).
      *> GR3 b): "When the USING phrase of the ASSIGN clause is specified, the file connector referenced by
      *> file-name-1 is associated with a physical file identified by the content of the data item referenced by
      *> data-name-1 in the runtime element that executes the OPEN, SORT, or MERGE statement." GR3's lead sentence
      *> fixes the timing: "The association occurs at the time of execution of an OPEN, SORT, or MERGE statement
      *> that referenced file-name-1." So ONE connector reaches TWO physical files in one run unit, and the file
      *> named by the file-name (dynf.txt) is never written at all - the CHK connector proves it (kb/Work PB324).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB324DY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DYNF ASSIGN USING WS-NAME
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-ST.
           SELECT OPTIONAL CHK ASSIGN TO "dynf.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-CK.
      *> GR3 b) applies "when the USING phrase of the ASSIGN clause is specified" with NO condition on the TO
      *> phrase, so where both are written the USING content wins and literal-1 is never used. §2023:12.4.5.3 GR4
      *> leaves any consistency rule between the two to the implementor, and WiseOwl COBOL defines none
      *> (docs/CONFORMANCE.md §7, DOC-A.1-10): an unrelated content is accepted, not diagnosed.
           SELECT MIX ASSIGN TO "pb324mix.dat" USING WS-NAME
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-MX.
           SELECT OPTIONAL CHK2 ASSIGN TO "pb324mix.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-CK.
       DATA DIVISION.
       FILE SECTION.
       FD  DYNF.
       01  DYN-REC PIC X(5).
       FD  CHK.
       01  CHK-REC PIC X(5).
       FD  MIX.
       01  MIX-REC PIC X(5).
       FD  CHK2.
       01  CHK2-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(20) VALUE SPACES.
       01  WS-ST   PIC XX.
       01  WS-CK   PIC XX.
       01  WS-MX   PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> An all-space content names no physical file, so the association cannot be made: §2023:12.4.5.3 GR3's closing
      *> sentence makes the OPEN unsuccessful and §2023:9.1.13.6 GR2 gives that failure its own status, '31'.
           OPEN OUTPUT DYNF.
           DISPLAY "BLANK=" WS-ST.
           MOVE "pb324a.dat" TO WS-NAME.
           OPEN OUTPUT DYNF.
           DISPLAY "OPENA=" WS-ST.
           MOVE "AAAAA" TO DYN-REC.
           WRITE DYN-REC.
           CLOSE DYNF.
           MOVE "pb324b.dat" TO WS-NAME.
           OPEN OUTPUT DYNF.
           DISPLAY "OPENB=" WS-ST.
           MOVE "BBBBB" TO DYN-REC.
           WRITE DYN-REC.
           CLOSE DYNF.
      *> Table 18, "INPUT (optional file) / File is unavailable": normal open, status '05'. dynf.txt - the path a
      *> file-name-derived assign target would have produced - was never created.
           OPEN INPUT CHK.
           DISPLAY "CHK=" WS-CK.
           CLOSE CHK.
      *> The association is re-made at EVERY OPEN, so the same connector reads back each file in turn.
           MOVE "pb324a.dat" TO WS-NAME.
           OPEN INPUT DYNF.
           READ DYNF.
           DISPLAY "READA=" DYN-REC.
           CLOSE DYNF.
           MOVE "pb324b.dat" TO WS-NAME.
           OPEN INPUT DYNF.
           READ DYNF.
           DISPLAY "READB=" DYN-REC.
           CLOSE DYNF.
      *> Both phrases written: WS-NAME still decides, and "pb324mix.dat" is never touched.
           MOVE "pb324e.dat" TO WS-NAME.
           OPEN OUTPUT MIX.
           DISPLAY "OPENM=" WS-MX.
           MOVE "EEEEE" TO MIX-REC.
           WRITE MIX-REC.
           CLOSE MIX.
           OPEN INPUT CHK2.
           DISPLAY "CHK2=" WS-CK.
           CLOSE CHK2.
           MOVE "pb324e.dat" TO WS-NAME.
           OPEN INPUT MIX.
           READ MIX.
           DISPLAY "READE=" MIX-REC.
           CLOSE MIX.
      *> DELETE FILE acts on the association the last OPEN established (§2023:14.9.10.4 GR20a - pb324b.dat.
           DELETE FILE DYNF.
           DISPLAY "DELB=" WS-ST.
           GOBACK.
END PROGRAM PB324DY.
*>--- test
*> id: pb1513_read_odo_record_exceeds_maximum
*> rules: [GR-9.1.13.6-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:9.1.13.6 item 4 b) - I-O status '34' for a READ of a record made variable by OCCURS DEPENDING ON.
      *> "I-O status = 34, A permanent error exists because of a boundary violation: ... b) A READ statement is
      *> unsuccessfully executed because the records are variable in length because of an OCCURS DEPENDING ON clause
      *> in the record in the associated record description entry and the associated DEPENDING ON item contains a
      *> value that makes the number of bytes in the record exceed the value specified or implied by the file
      *> description entry."
      *> The FD below has no RECORD clause, so §2023:13.18.43.4 GR5 implies the largest record description: OD-R is 2 bytes
      *> of count plus an X table of up to 10 = 12 bytes, and a record's size at count N is 2 + N (GR13 c)). So the
      *> READ is unsuccessful exactly when the count that lands in OD-N exceeds 10: 03 and 10 fit, 11 and 99 do not.
      *> An unsuccessful READ runs no NOT AT END (§2023:9.1.13.1: for a fatal condition "Any NOT AT END or NOT INVALID KEY phrase specified for that statement is ignored"), and
      *> the permanent error it is (§2023:9.1.13.1) REMAINS IN EFFECT for every later statement until the CLOSE
      *> (Annex A.1 item 105, DOC-A.1-105) - the fourth READ below fails although its own record is the legal 03.
      *>
      *> WHY EACH LEG CAN FAIL: the writer FD (a PIC X(12) record on the same physical file) gives the records any
      *> count; before the fix every READ answered '00' and delivered a count past the table's maximum.
      *>   SEQ  - a sequential-organization READ (SequentialIoEmitter): 03 -> 00, 10 -> 00, 11 -> 34, then the
      *>          error in effect on the next READ, the CLOSE ending it, a fresh OPEN reading 03 -> 00 again.
      *>   REL  - the keyed READ arm (KeyedIoEmitter) over a RELATIVE file: slot 3 (10) -> 00, slot 2 (11) -> 34,
      *>          slot 1 (a legal 03) -> 34 again for the condition in effect, CLOSE, reopen, slot 1 -> 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1513OD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OD ASSIGN TO "pb1513s.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT ODW ASSIGN TO "pb1513s.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT ODR ASSIGN TO "pb1513r.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKR FILE STATUS IS FS.
           SELECT ODRW ASSIGN TO "pb1513r.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKW.
           SELECT SRT ASSIGN TO "pb1513srt.dat".
           SELECT SOUT ASSIGN TO "pb1513o.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OPTIONAL CHK ASSIGN TO "pb1513o.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FSC.
       DATA DIVISION.
       FILE SECTION.
       FD  OD.
       01  OD-R.
           05 OD-N PIC 99.
           05 OD-T PIC X OCCURS 1 TO 10 TIMES DEPENDING ON OD-N.
       FD  ODW.
       01  ODW-R PIC X(12).
       FD  ODR.
       01  ODR-R.
           05 ODR-N PIC 99.
           05 ODR-T PIC X OCCURS 1 TO 10 TIMES DEPENDING ON ODR-N.
       FD  ODRW.
       01  ODRW-R PIC X(12).
       SD  SRT.
       01  SRT-R PIC X(12).
       FD  SOUT.
       01  SOUT-R PIC X(12).
       FD  CHK.
       01  CHK-R PIC X(12).
       WORKING-STORAGE SECTION.
       01  FSC PIC XX.
       01  FS  PIC XX.
       01  RKR PIC 9.
       01  RKW PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT ODW.
           MOVE "03ABCDEFGHIJ" TO ODW-R.
           WRITE ODW-R.
           MOVE "10ABCDEFGHIJ" TO ODW-R.
           WRITE ODW-R.
           MOVE "11ABCDEFGHIJ" TO ODW-R.
           WRITE ODW-R.
           MOVE "03ABCDEFGHIJ" TO ODW-R.
           WRITE ODW-R.
           CLOSE ODW.
           OPEN INPUT OD.
           READ OD NOT AT END DISPLAY "SEQ1 NAE N=" OD-N END-READ.
           DISPLAY "SEQ1 " FS.
           READ OD NOT AT END DISPLAY "SEQ2 NAE N=" OD-N END-READ.
           DISPLAY "SEQ2 " FS.
           READ OD NOT AT END DISPLAY "SEQ3 NAE" END-READ.
           DISPLAY "SEQ3 " FS.
           READ OD NOT AT END DISPLAY "SEQ4 NAE" END-READ.
           DISPLAY "SEQ4 " FS.
           CLOSE OD.
           DISPLAY "CLOSE " FS.
           OPEN INPUT OD.
           READ OD NOT AT END DISPLAY "SEQ5 NAE N=" OD-N END-READ.
           DISPLAY "SEQ5 " FS.
           CLOSE OD.
           OPEN OUTPUT ODRW.
           MOVE 1 TO RKW.
           MOVE "03ABCDEFGHIJ" TO ODRW-R.
           WRITE ODRW-R.
           MOVE 2 TO RKW.
           MOVE "11ABCDEFGHIJ" TO ODRW-R.
           WRITE ODRW-R.
           MOVE 3 TO RKW.
           MOVE "10ABCDEFGHIJ" TO ODRW-R.
           WRITE ODRW-R.
           CLOSE ODRW.
           OPEN INPUT ODR.
           MOVE 3 TO RKR.
           READ ODR NOT INVALID KEY DISPLAY "REL3 NIK N=" ODR-N END-READ.
           DISPLAY "REL3 " FS.
           MOVE 2 TO RKR.
           READ ODR NOT INVALID KEY DISPLAY "REL2 NIK" END-READ.
           DISPLAY "REL2 " FS.
           MOVE 1 TO RKR.
           READ ODR NOT INVALID KEY DISPLAY "REL1 NIK" END-READ.
           DISPLAY "REL1 " FS.
           CLOSE ODR.
           DISPLAY "CLOSE " FS.
           OPEN INPUT ODR.
           MOVE 1 TO RKR.
           READ ODR NOT INVALID KEY DISPLAY "REL1B NIK N=" ODR-N END-READ.
           DISPLAY "REL1B " FS.
           CLOSE ODR.
      *> SRT - the implicit READ of a SORT's USING transfer is "as if a READ statement": the same file, whose third
      *> record (11) is too long, ends the retrieval with '34' and the fatal status terminates the SORT, so no
      *> GIVING file is ever created (CHK finds it absent: '05'); the sort of the all-legal file DOES produce it.
           DELETE FILE SOUT.
           SORT SRT ON ASCENDING KEY SRT-R USING OD GIVING SOUT.
           OPEN INPUT CHK.
           DISPLAY "SORT1 CHK=" FSC.
           CLOSE CHK.
           CLOSE OD.
           OPEN OUTPUT ODW.
           MOVE "10ABCDEFGHIJ" TO ODW-R.
           WRITE ODW-R.
           MOVE "03ABCDEFGHIJ" TO ODW-R.
           WRITE ODW-R.
           CLOSE ODW.
           SORT SRT ON ASCENDING KEY SRT-R USING OD GIVING SOUT.
           OPEN INPUT CHK.
           DISPLAY "SORT2 CHK=" FSC.
           READ CHK.
           DISPLAY "SORT2 1=" CHK-R.
           READ CHK.
           DISPLAY "SORT2 2=" CHK-R.
           CLOSE CHK.
           DELETE FILE SOUT.
           GOBACK.
END PROGRAM PB1513OD.
*>--- test
*> id: pb1880_odo_read_34_exception_paths
*> rules: [GR-9.1.13.6-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:9.1.13.6 item 4 b): the '34' of a READ whose OCCURS DEPENDING ON item makes the record too long,
      *> through every way a program can be equipped (or not) to see it. The record is a 2-byte header plus a table of
      *> 1 TO 10 characters counted by the header's own field; the file description implies 12 bytes (§2023:13.18.43.4 GR5a),
      *> so the second record on the medium (count 11, 13 bytes) is the one that fails, and the third (count 03) is a
      *> legal record that fails too because the permanent error REMAINS IN EFFECT (§2023:9.1.13.1) until a CLOSE.
      *>   EU  no FILE STATUS clause, a USE procedure for the file: the declarative runs once for each unsuccessful
      *>       READ (the second and the third), and execution continues after the READ (Annex A.1 item 103,
      *>       docs/CONFORMANCE.md DOC-A.1-103: "execution continues if the file connector has a FILE STATUS clause or a
      *>       USE procedure applied to the statement").
      *>   EB  both a FILE STATUS clause and the USE procedure: the procedure runs and sees '34' in the status item.
      *>   RU  the same for a RELATIVE file (the keyed READ arm), USE procedure only: the failing record is slot 2.
      *>   EN  neither a FILE STATUS clause nor a USE procedure (and an AT END phrase, which covers only the at-end
      *>       condition, §2023:9.1.13.4): the status is fatal (§2023:9.1.13.1: a status beginning with 3 is a fatal exception
      *>       condition) and nothing is equipped to see it, so the run unit terminates abnormally at that READ - the
      *>       line "NOT REACHED" is never displayed.
      *>   SP  a FILE STATUS clause and an AT END / NOT AT END pair (no USE procedure) on the sequential file; RP the same
      *>       with an INVALID KEY / NOT INVALID KEY pair on the RELATIVE file. A '34' is neither the at end condition
      *>       (§2023:9.1.13.4) nor the invalid key condition (§2023:9.1.13.5), so the FILE STATUS clause sees it, execution
      *>       continues after the READ, and NEITHER phrase of either pair runs (the AT END and INVALID KEY phrases are
      *>       for their own conditions, §2023:14.9.30.4 GR13): a '34' that reached the AT END or INVALID KEY imperative would
      *>       print an "SPn AE" / "RPn IK" line.
      *> In every unsuccessful READ the NOT AT END (or NOT INVALID KEY) phrase is ignored (§2023:9.1.13.1: "Any NOT AT END or
      *> NOT INVALID KEY phrase specified for that statement is ignored").
      *> WHY EACH LEG CAN FAIL: a '34' that skipped the declarative would print no USE line; one that ran the NOT AT END
      *> phrase would print an NAE line for the failing READ; one that let the run unit continue at EN would print
      *> NOT REACHED; one that took the AT END or INVALID KEY phrase for a '34' would print SP2 AE or RP2 IK; one that forgot the condition in effect would run the declarative only once per file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1880EX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EU ASSIGN TO "pb1880ex.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT EB ASSIGN TO "pb1880ex.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FSB.
           SELECT EN ASSIGN TO "pb1880ex.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT EW ASSIGN TO "pb1880ex.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SP ASSIGN TO "pb1880ex.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FSP.
           SELECT RP ASSIGN TO "pb1880exr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKP FILE STATUS IS FSR.
           SELECT RU ASSIGN TO "pb1880exr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKU.
           SELECT RW ASSIGN TO "pb1880exr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKW.
       DATA DIVISION.
       FILE SECTION.
       FD  EU.
       01  EU-R.
           05 EU-N PIC 99.
           05 EU-T PIC X OCCURS 1 TO 10 TIMES DEPENDING ON EU-N.
       FD  EB.
       01  EB-R.
           05 EB-N PIC 99.
           05 EB-T PIC X OCCURS 1 TO 10 TIMES DEPENDING ON EB-N.
       FD  EN.
       01  EN-R.
           05 EN-N PIC 99.
           05 EN-T PIC X OCCURS 1 TO 10 TIMES DEPENDING ON EN-N.
       FD  EW.
       01  EW-R PIC X(12).
       FD  SP.
       01  SP-R.
           05 SP-N PIC 99.
           05 SP-T PIC X OCCURS 1 TO 10 TIMES DEPENDING ON SP-N.
       FD  RP.
       01  RP-R.
           05 RP-N PIC 99.
           05 RP-T PIC X OCCURS 1 TO 10 TIMES DEPENDING ON RP-N.
       FD  RU.
       01  RU-R.
           05 RU-N PIC 99.
           05 RU-T PIC X OCCURS 1 TO 10 TIMES DEPENDING ON RU-N.
       FD  RW.
       01  RW-R PIC X(12).
       WORKING-STORAGE SECTION.
       01  FSB PIC XX.
       01  FSP PIC XX.
       01  FSR PIC XX.
       01  RKP PIC 9.
       01  RKU PIC 9.
       01  RKW PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       USE-EU SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON EU.
       USE-EU-P.
           DISPLAY "USE-EU".
       USE-EB SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON EB.
       USE-EB-P.
           DISPLAY "USE-EB FSB=" FSB.
       USE-RU SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RU.
       USE-RU-P.
           DISPLAY "USE-RU".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT EW.
           MOVE "03ABCDEFGHIJ" TO EW-R.
           WRITE EW-R.
           MOVE "11ABCDEFGHIJ" TO EW-R.
           WRITE EW-R.
           MOVE "03ABCDEFGHIJ" TO EW-R.
           WRITE EW-R.
           CLOSE EW.
           OPEN INPUT EU.
           READ EU NOT AT END DISPLAY "EU1 NAE N=" EU-N END-READ.
           READ EU NOT AT END DISPLAY "EU2 NAE" END-READ.
           READ EU NOT AT END DISPLAY "EU3 NAE" END-READ.
           CLOSE EU.
           OPEN INPUT EB.
           READ EB NOT AT END DISPLAY "EB1 NAE N=" EB-N END-READ.
           DISPLAY "EB1 " FSB.
           READ EB NOT AT END DISPLAY "EB2 NAE" END-READ.
           DISPLAY "EB2 " FSB.
           READ EB NOT AT END DISPLAY "EB3 NAE" END-READ.
           DISPLAY "EB3 " FSB.
           CLOSE EB.
           DISPLAY "EB-CLOSE " FSB.
           OPEN OUTPUT RW.
           MOVE 1 TO RKW.
           MOVE "03ABCDEFGHIJ" TO RW-R.
           WRITE RW-R.
           MOVE 2 TO RKW.
           MOVE "11ABCDEFGHIJ" TO RW-R.
           WRITE RW-R.
           CLOSE RW.
           OPEN INPUT RU.
           MOVE 1 TO RKU.
           READ RU NOT INVALID KEY DISPLAY "RU1 NIK N=" RU-N END-READ.
           MOVE 2 TO RKU.
           READ RU NOT INVALID KEY DISPLAY "RU2 NIK" END-READ.
           MOVE 1 TO RKU.
           READ RU NOT INVALID KEY DISPLAY "RU3 NIK" END-READ.
           CLOSE RU.
           OPEN INPUT SP.
           READ SP AT END DISPLAY "SP1 AE" NOT AT END DISPLAY "SP1 NAE N=" SP-N END-READ.
           DISPLAY "SP1 " FSP.
           READ SP AT END DISPLAY "SP2 AE" NOT AT END DISPLAY "SP2 NAE" END-READ.
           DISPLAY "SP2 " FSP.
           READ SP AT END DISPLAY "SP3 AE" NOT AT END DISPLAY "SP3 NAE" END-READ.
           DISPLAY "SP3 " FSP.
           CLOSE SP.
           OPEN INPUT RP.
           MOVE 1 TO RKP.
           READ RP INVALID KEY DISPLAY "RP1 IK" NOT INVALID KEY DISPLAY "RP1 NIK N=" RP-N END-READ.
           DISPLAY "RP1 " FSR.
           MOVE 2 TO RKP.
           READ RP INVALID KEY DISPLAY "RP2 IK" NOT INVALID KEY DISPLAY "RP2 NIK" END-READ.
           DISPLAY "RP2 " FSR.
           MOVE 1 TO RKP.
           READ RP INVALID KEY DISPLAY "RP3 IK" NOT INVALID KEY DISPLAY "RP3 NIK" END-READ.
           DISPLAY "RP3 " FSR.
           CLOSE RP.
           OPEN INPUT EN.
           READ EN AT END DISPLAY "EN AT END" NOT AT END DISPLAY "EN1 NAE N=" EN-N END-READ.
           READ EN AT END DISPLAY "EN AT END" NOT AT END DISPLAY "EN2 NAE" END-READ.
           DISPLAY "NOT REACHED".
           CLOSE EN.
           GOBACK.
END PROGRAM PB1880EX.
*>--- test
*> id: pb1880_odo_read_bit_table
*> rules: [GR-9.1.13.6-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:9.1.13.6 item 4 b) over an OCCURS DEPENDING ON table of USAGE BIT items: "A READ statement is
      *> unsuccessfully executed because the records are variable in length because of an OCCURS DEPENDING ON clause in
      *> the record ... and the associated DEPENDING ON item contains a value that makes the number of bytes in the
      *> record exceed the value specified or implied by the file description entry" - '34'. The unit of the comparison
      *> is the BYTE, and a record whose last item ends inside a byte still occupies that whole byte (§2023:13.18.43.4 GR4:
      *> "If the last data item in the logical record does not end at a byte boundary, the record size includes the
      *> entire byte in which that data item ends"). The record below is the two-byte count N plus a table of 1 TO 20
      *> bits, so its size at a count N is 2 + ceil(N / 8) bytes and the file description IMPLIES the largest
      *> description, 2 + ceil(20 / 8) = 5 bytes (§2023:13.18.43.4 GR5a). The record is unsuccessful exactly when
      *> 2 + ceil(N / 8) exceeds 5, i.e. when N exceeds 24:
      *>   N = 20  - 5 bytes                 -> '00'
      *>   N = 24  - 5 bytes (3 whole bytes of bits; more than the table's 20, still no more than 5 BYTES) -> '00'
      *>   N = 25  - 6 bytes                 -> '34'
      *> then the permanent error REMAINS IN EFFECT (§2023:9.1.13.1) - the fourth READ, whose own count (the legal 20) would
      *> succeed, answers '34' again - and CLOSE ends it (Annex A.1 item 105, DOC-A.1-105), so the reopened READ of the
      *> first record is '00' again.
      *> WHY EACH LEG CAN FAIL: a comparison in BITS against the table's 20 would refuse N = 24 ('34'); one that
      *> rounded the last item's partial byte DOWN (25 bits as 3 bytes) would answer '00' for N = 25; one that skipped
      *> the rule would answer '00' at the third READ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1880BT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BT ASSIGN TO "pb1880bt.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT BTW ASSIGN TO "pb1880bt.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  BT.
       01  BT-R.
           05 BT-N PIC 99.
           05 BT-T PIC 1 USAGE BIT OCCURS 1 TO 20 TIMES DEPENDING ON BT-N.
       FD  BTW.
       01  BTW-R PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT BTW.
           MOVE "20ABC" TO BTW-R.
           WRITE BTW-R.
           MOVE "24ABC" TO BTW-R.
           WRITE BTW-R.
           MOVE "25ABC" TO BTW-R.
           WRITE BTW-R.
           MOVE "20ABC" TO BTW-R.
           WRITE BTW-R.
           CLOSE BTW.
           OPEN INPUT BT.
           READ BT NOT AT END DISPLAY "BT1 NAE N=" BT-N END-READ.
           DISPLAY "BT1 " FS.
           READ BT NOT AT END DISPLAY "BT2 NAE N=" BT-N END-READ.
           DISPLAY "BT2 " FS.
           READ BT NOT AT END DISPLAY "BT3 NAE N=" BT-N END-READ.
           DISPLAY "BT3 " FS.
           READ BT NOT AT END DISPLAY "BT4 NAE N=" BT-N END-READ.
           DISPLAY "BT4 " FS.
           CLOSE BT.
           DISPLAY "CLOSE " FS.
           OPEN INPUT BT.
           READ BT NOT AT END DISPLAY "BT5 NAE N=" BT-N END-READ.
           DISPLAY "BT5 " FS.
           CLOSE BT.
           GOBACK.
END PROGRAM PB1880BT.
*>--- test
*> id: pb1880_odo_read_depending_item_outside_record
*> rules: [GR-9.1.13.6-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:9.1.13.6 item 4 b) when the DEPENDING ON item LIES OUTSIDE THE RECORD. The rule makes the READ
      *> unsuccessful when "the associated DEPENDING ON item contains a value that makes the number of bytes in the record
      *> exceed the value specified or implied by the file description entry" - it does not require that item to be a
      *> field of the record, and a record whose table is counted by a WORKING-STORAGE item is judged by that item's
      *> value when the READ completes (docs/CONFORMANCE.md D-ODO2). The READ itself does not set
      *> the item, so the program does; the record on the medium is the same 12 bytes in every case.
      *> The record is 2 bytes of header plus a table of 1 TO 10 characters; the file description implies the largest
      *> description, 12 bytes (§2023:13.18.43.4 GR5a), and the record's size at the count N is 2 + N (GR13 c)). So:
      *>   WS-N = 03  ->  5 bytes   '00'
      *>   WS-N = 10  -> 12 bytes   '00'
      *>   WS-N = 11  -> 13 bytes   '34'
      *> The permanent error REMAINS IN EFFECT (§2023:9.1.13.1), so the READ after it answers '34' although its own count (03)
      *> would fit, and CLOSE ends it (Annex A.1 item 105, DOC-A.1-105). The record area is not used to find the count:
      *> the header "99" read from the medium changes nothing about the verdict.
      *> WHY EACH LEG CAN FAIL: a check that looked only at a count held INSIDE the record would read the header "99" and
      *> answer '34' at the first READ; one that did not read the outside item after the READ would answer '00' at the third.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1880OU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OU ASSIGN TO "pb1880ou.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT OUW ASSIGN TO "pb1880ou.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OU.
       01  OU-R.
           05 OU-H PIC XX.
           05 OU-T PIC X OCCURS 1 TO 10 TIMES DEPENDING ON WS-N.
       FD  OUW.
       01  OUW-R PIC X(12).
       WORKING-STORAGE SECTION.
       01  FS   PIC XX.
       01  WS-N PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT OUW.
           MOVE "99ABCDEFGHIJ" TO OUW-R.
           WRITE OUW-R.
           WRITE OUW-R.
           WRITE OUW-R.
           WRITE OUW-R.
           CLOSE OUW.
           OPEN INPUT OU.
           MOVE 3 TO WS-N.
           READ OU NOT AT END DISPLAY "OU1 NAE H=" OU-H END-READ.
           DISPLAY "OU1 " FS.
           MOVE 10 TO WS-N.
           READ OU NOT AT END DISPLAY "OU2 NAE H=" OU-H END-READ.
           DISPLAY "OU2 " FS.
           MOVE 11 TO WS-N.
           READ OU NOT AT END DISPLAY "OU3 NAE" END-READ.
           DISPLAY "OU3 " FS.
           MOVE 3 TO WS-N.
           READ OU NOT AT END DISPLAY "OU4 NAE" END-READ.
           DISPLAY "OU4 " FS.
           CLOSE OU.
           DISPLAY "CLOSE " FS.
           OPEN INPUT OU.
           MOVE 3 TO WS-N.
           READ OU NOT AT END DISPLAY "OU5 NAE H=" OU-H END-READ.
           DISPLAY "OU5 " FS.
           CLOSE OU.
           GOBACK.
END PROGRAM PB1880OU.
*>--- test
*> id: pb1880_odo_read_explicit_record_clause
*> rules: [GR-9.1.13.6-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:9.1.13.6 item 4 b) - I-O status '34' for a READ of a record made variable by OCCURS DEPENDING ON,
      *> when the file description carries an EXPLICIT RECORD clause. The rule names "the value specified or implied by the
      *> file description entry": "A READ statement is unsuccessfully executed because the records are variable in length
      *> because of an OCCURS DEPENDING ON clause in the record in the associated record description entry and the
      *> associated DEPENDING ON item contains a value that makes the number of bytes in the record exceed the value
      *> specified or implied by the file description entry." The sibling golden pb1513_read_odo_record_exceeds_maximum
      *> covers the IMPLIED value (no RECORD clause: the largest description, §2023:13.18.43.4 GR5); this one covers the
      *> SPECIFIED value, which a record clause can set ABOVE the largest description (§2023:13.18.43.3 SR3 forbids only a
      *> description larger than integer-1). The record's size at a count N is the fixed part plus N occurrences
      *> (§2023:13.18.43.4 GR13c; docs/CONFORMANCE.md D-ODO2), so the READ is unsuccessful exactly when 2 + N exceeds the specified value.
      *>   OC  RECORD CONTAINS 14 CHARACTERS (Format 1, §2023:13.18.43.4 GR6), table 1 TO 12: the specified value 14 equals the
      *>       description's own maximum. N = 12 is 14 bytes - not more than 14 - so '00'; N = 13 is 15 bytes: '34'.
      *>   OE  RECORD CONTAINS 16 CHARACTERS over the same 14-byte description: the specified value is 16, not the implied
      *>       14. N = 14 is 16 bytes, which does not exceed 16, so '00' (a READ that took the implied value would answer
      *>       '34'); N = 15 is 17 bytes: '34'.
      *>   OV  RECORD IS VARYING IN SIZE FROM 2 TO 16 CHARACTERS (Format 2, §2023:13.18.43.4 GR7: integer-3 "specifies the maximum number of bytes in any record of the file"): the specified value is the
      *>       range's upper bound, 16 - the same two counts, the same two answers, on a variable-length file.
      *> An unsuccessful READ runs no NOT AT END phrase (§2023:9.1.13.1: for a fatal condition "Any NOT AT END or NOT INVALID KEY
      *> phrase specified for that statement is ignored"), and sets FILE STATUS to '34'.
      *> WHY EACH LEG CAN FAIL: the writer FD (PIC X on the same physical file) gives every record any count, and a leg that
      *> ignored the explicit value would answer '34' at OE's N = 14 and OV's N = 14; a leg that ignored the rule altogether
      *> would answer '00' at the second READ of each file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1880OA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OC ASSIGN TO "pb1880oc.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT OCW ASSIGN TO "pb1880oc.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OE ASSIGN TO "pb1880oe.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT OEW ASSIGN TO "pb1880oe.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OV ASSIGN TO "pb1880ov.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT OVW ASSIGN TO "pb1880ov.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OC RECORD CONTAINS 14 CHARACTERS.
       01  OC-R.
           05 OC-N PIC 99.
           05 OC-T PIC X OCCURS 1 TO 12 TIMES DEPENDING ON OC-N.
       FD  OCW RECORD CONTAINS 14 CHARACTERS.
       01  OCW-R PIC X(14).
       FD  OE RECORD CONTAINS 16 CHARACTERS.
       01  OE-R.
           05 OE-N PIC 99.
           05 OE-T PIC X OCCURS 1 TO 12 TIMES DEPENDING ON OE-N.
       FD  OEW RECORD CONTAINS 16 CHARACTERS.
       01  OEW-R PIC X(16).
       FD  OV RECORD IS VARYING IN SIZE FROM 2 TO 16 CHARACTERS
               DEPENDING ON OV-L.
       01  OV-R.
           05 OV-N PIC 99.
           05 OV-T PIC X OCCURS 1 TO 12 TIMES DEPENDING ON OV-N.
       FD  OVW RECORD IS VARYING IN SIZE FROM 2 TO 16 CHARACTERS
               DEPENDING ON OVW-L.
       01  OVW-R PIC X(16).
       WORKING-STORAGE SECTION.
       01  FS    PIC XX.
       01  OV-L  PIC 99.
       01  OVW-L PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT OCW.
           MOVE "12ABCDEFGHIJKL" TO OCW-R.
           WRITE OCW-R.
           MOVE "13ABCDEFGHIJKL" TO OCW-R.
           WRITE OCW-R.
           CLOSE OCW.
           OPEN INPUT OC.
           READ OC NOT AT END DISPLAY "OC1 NAE N=" OC-N END-READ.
           DISPLAY "OC1 " FS.
           READ OC NOT AT END DISPLAY "OC2 NAE N=" OC-N END-READ.
           DISPLAY "OC2 " FS.
           CLOSE OC.
           OPEN OUTPUT OEW.
           MOVE "14ABCDEFGHIJKLMN" TO OEW-R.
           WRITE OEW-R.
           MOVE "15ABCDEFGHIJKLMN" TO OEW-R.
           WRITE OEW-R.
           CLOSE OEW.
           OPEN INPUT OE.
           READ OE NOT AT END DISPLAY "OE1 NAE N=" OE-N END-READ.
           DISPLAY "OE1 " FS.
           READ OE NOT AT END DISPLAY "OE2 NAE N=" OE-N END-READ.
           DISPLAY "OE2 " FS.
           CLOSE OE.
           OPEN OUTPUT OVW.
           MOVE 16 TO OVW-L.
           MOVE "14ABCDEFGHIJKLMN" TO OVW-R.
           WRITE OVW-R.
           MOVE "15ABCDEFGHIJKLMN" TO OVW-R.
           WRITE OVW-R.
           CLOSE OVW.
           OPEN INPUT OV.
           READ OV NOT AT END DISPLAY "OV1 NAE N=" OV-N END-READ.
           DISPLAY "OV1 " FS.
           READ OV NOT AT END DISPLAY "OV2 NAE N=" OV-N END-READ.
           DISPLAY "OV2 " FS.
           CLOSE OV.
           GOBACK.
END PROGRAM PB1880OA.
*>--- test
*> id: pb323_open_presence_arms
*> rules: [GR-9.1.13.6-5, GR-12.4.5.3-2, GR-14.9.27.4-3]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB323PRES.
      *> kb/Work PB323 - the PORTABLE half of the OPEN presence decision.
      *> GR3's authority arm needs a file the process may not read, which
      *> no .cob can arrange, so it is pinned by
      *> unit:FileAuthorityPresenceTests. THIS program pins the other two
      *> answers of the same probe - ABSENT and PRESENT - across all three
      *> organizations and both OPTIONAL states, because PB323 replaced
      *> every connector's File.Exists with the shared three-state
      *> HostFile.Probe and a refactor that got Absent wrong would be a
      *> far louder defect than the one it fixed.
      *> 9.1.13.6 5): I-O status 35 "because an OPEN statement with the
      *> INPUT, I-O, or EXTEND phrase is attempted on a file that is not
      *> described as optional and the physical file is not present".
      *> 14.9.27.4 13): "If the file is not present, and the INPUT phrase
      *> is specified in the OPEN statement, and the OPTIONAL clause is
      *> specified" - Table 18's "Normal open; the first read causes the
      *> at end condition", so '05' then 9.1.13.4 1)'s '10'.
      *> 14.9.27.4 17): "If the file is not present, and the EXTEND or I-O
      *> phrase is specified ... and the OPTIONAL clause is specified, the
      *> OPEN statement creates the file" - '05', and the file is there
      *> afterwards.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "pb323sq.dat"
               ORGANIZATION SEQUENTIAL
               FILE STATUS IS WS-ST.
           SELECT OPTIONAL SQO ASSIGN TO "pb323sqo.dat"
               ORGANIZATION SEQUENTIAL
               FILE STATUS IS WS-ST.
           SELECT RL ASSIGN TO "pb323rl.dat"
               ORGANIZATION RELATIVE ACCESS SEQUENTIAL
               FILE STATUS IS WS-ST.
           SELECT OPTIONAL RLO ASSIGN TO "pb323rlo.dat"
               ORGANIZATION RELATIVE ACCESS SEQUENTIAL
               FILE STATUS IS WS-ST.
           SELECT IX ASSIGN TO "pb323ix.dat"
               ORGANIZATION INDEXED ACCESS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-ST.
           SELECT OPTIONAL IXO ASSIGN TO "pb323ixo.dat"
               ORGANIZATION INDEXED ACCESS SEQUENTIAL
               RECORD KEY IS IXO-KEY
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD SQ.
       01 SQ-REC PIC X(8).
       FD SQO.
       01 SQO-REC PIC X(8).
       FD RL.
       01 RL-REC PIC X(8).
       FD RLO.
       01 RLO-REC PIC X(8).
       FD IX.
       01 IX-REC.
          05 IX-KEY PIC X(4).
          05 IX-PAD PIC X(4).
       FD IXO.
       01 IXO-REC.
          05 IXO-KEY PIC X(4).
          05 IXO-PAD PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> ---- ABSENT, NOT OPTIONAL: 9.1.13.6 5) '35', every organization.
           OPEN INPUT SQ
           DISPLAY "SQ-ABS-IN=" WS-ST
           OPEN I-O RL
           DISPLAY "RL-ABS-IO=" WS-ST
           OPEN EXTEND IX
           DISPLAY "IX-ABS-EX=" WS-ST
      *> ---- ABSENT, OPTIONAL, INPUT: 14.9.27.4 13) - '05', and the
      *> ---- first READ is 9.1.13.4 1)'s at end '10'.
           OPEN INPUT SQO
           DISPLAY "SQO-ABS-IN=" WS-ST
           READ SQO AT END CONTINUE END-READ
           DISPLAY "SQO-READ=" WS-ST
           CLOSE SQO
           OPEN INPUT IXO
           DISPLAY "IXO-ABS-IN=" WS-ST
           READ IXO AT END CONTINUE END-READ
           DISPLAY "IXO-READ=" WS-ST
           CLOSE IXO
      *> ---- ABSENT, OPTIONAL, EXTEND: 14.9.27.4 17) - '05' and CREATED,
      *> ---- so the next OPEN INPUT finds it PRESENT ('00').
           OPEN EXTEND RLO
           DISPLAY "RLO-ABS-EX=" WS-ST
           MOVE "RRRRRRRR" TO RLO-REC
           WRITE RLO-REC
           CLOSE RLO
           OPEN INPUT RLO
           DISPLAY "RLO-PRE-IN=" WS-ST
           READ RLO AT END CONTINUE END-READ
           DISPLAY "RLO-READ=" WS-ST
           DISPLAY "RLO-REC=" RLO-REC
           CLOSE RLO
      *> ---- PRESENT, NOT OPTIONAL: the probe's other answer.
           OPEN OUTPUT SQ
           MOVE "SSSSSSSS" TO SQ-REC
           WRITE SQ-REC
           CLOSE SQ
           OPEN INPUT SQ
           DISPLAY "SQ-PRE-IN=" WS-ST
           READ SQ AT END CONTINUE END-READ
           DISPLAY "SQ-REC=" SQ-REC
           CLOSE SQ
      *> ---- Leave no files behind (the corpus runner reuses its cwd).
           DELETE FILE SQ
           DELETE FILE RLO
           DISPLAY "CLEAN=" WS-ST
           GOBACK.
END PROGRAM PB323PRES.
