      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb140_close_status
      *> rules: [GR-9.1.13.7-2, GR-14.9.6.4-1, GR-14.9.6.4-4, GR-14.9.6.4-6, GR-14.9.6.4-8, 1985-GR-VII.4.2.4-1, 1985-GR-VII.4.2.4-5, 1985-GR-VII.4.2.4-7, 1985-GR-VIII.4.2.4-1, 1985-GR-VIII.4.2.4-3, 1985-GR-VIII.4.2.4-4, 1985-GR-VIII.4.2.4-6, 1985-GR-IX.4.2.4-1, 1985-GR-IX.4.2.4-3, 1985-GR-IX.4.2.4-4, 1985-GR-IX.4.2.4-6, 1985-GR-XIII.4.2.4-1, 1985-GR-XIII.4.2.4-4, 1985-GR-XIII.4.2.4-6]
      *> accept: [85]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB140CS.
      *> kb/Work PB140 - ISO 14.9.6.4 GR1 ('42' not open), GR8 (a closed
      *> file reopens, never '41'), 9.1.13.2 item 6 (REEL/UNIT on a
      *> non-reel medium: successful '07'), and GR6: for an absent
      *> OPTIONAL input file NO unit processing is performed - CLOSE UNIT
      *> answers the plain-successful '00', and the FPI is unchanged.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb140cs.dat"
               FILE STATUS IS WS-ST.
           SELECT OPTIONAL G ASSIGN TO "pb140csg.dat"
               FILE STATUS IS WS-GT.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(8).
       FD G.
       01 G-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       01 WS-GT PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT S
           DISPLAY "OPENS=" WS-ST
           MOVE "DATA0001" TO S-REC
           WRITE S-REC
           CLOSE S
           DISPLAY "CLOSE1=" WS-ST
           CLOSE S
           DISPLAY "CLOSE2=" WS-ST
           OPEN INPUT S
           DISPLAY "REOPEN=" WS-ST
           CLOSE S UNIT
           DISPLAY "UNIT=" WS-ST
           CLOSE S
           DISPLAY "CLOSE3=" WS-ST
           OPEN INPUT G
           DISPLAY "OPTG=" WS-GT
           CLOSE G UNIT
           DISPLAY "GUNIT=" WS-GT
           CLOSE G
           DISPLAY "GCLOSE=" WS-GT
           EXIT PROGRAM.
       END PROGRAM PB140CS.
      *>--- test
      *> id: pb1168_rs_rewrite_size_gr16
      *> rules: [GR-9.1.13.7-4, GR-14.9.35.4-14, GR-14.9.35.4-16]
      *> accept: [85, 2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1168 -- a REWRITE on a RECORD sequential file whose
      *> record-name-1 is not the size of the record being replaced.
      *>   python scripts/spec/cite.py --check 14.9.35.4 "For a record
      *>   sequential file, if the number of bytes in the data item
      *>   referenced by identifier-1, the runtime representation of
      *>   literal-1, or the record referenced by record-name-1 is not
      *>   equal to the number of bytes in the record being replaced,
      *>   the execution of the REWRITE statement is unsuccessful"
      *>                                          -> OK  §2023:14.9.35.4 GR16
      *>   python scripts/spec/cite.py --check 13.18.43.4 "Integer-1
      *>   specifies the number of bytes contained in each record in
      *>   the file."                             -> OK  §2023:13.18.43.4 GR6
      *>   python scripts/spec/cite.py --check 14.9.35.4 "If the
      *>   execution of the REWRITE statement is unsuccessful, no
      *>   logical record updating takes place"   -> OK  §2023:14.9.35.4 GR14
      *> F has no RECORD clause and no variable-length record, so its
      *> implicit clause is format 1 with integer-1 = 20, the largest
      *> record (§2023:13.18.43.4 GR5a): every record in the file is 20
      *> bytes. REWRITE R1 sends a 10-byte record-name-1 over the
      *> 20-byte record 2 -- not equal -- so it is unsuccessful with
      *> '44' and record 2 keeps its 20 B's (GR16, GR14). REWRITE R2
      *> sends 20 bytes over record 3 -- equal -- so it succeeds with
      *> '00' and record 3 becomes 20 D's. G has an explicit RECORD
      *> CONTAINS 12 over a single 8-byte record: the record-name-1 is
      *> never the 12 bytes of a record in G, so its REWRITE is '44'.
      *> Before PB1168 the equality test ran only for a VARYING file,
      *> so both R1 and G1 were padded and replaced the record with
      *> '00'.
      *> AT 85 (pb1168_rs_rewrite_size_gr16.85.out; kb/Work PB6966):
      *> §1985:VII.4.5.4 GR10 compares the character positions of the
      *> record, and §1985:II.2.1.4.1 makes every record of a fixed
      *> length file the one size (integer-1; for F the largest record,
      *> §1985:II.2.1.4.3), so R1 and G1 release records equal to the
      *> ones replaced: '00'.  The record area is shared, so REC2 is
      *> R1's ten X over the area's tail of B, and GREC the new G1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1168RS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1168rs.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
           SELECT G ASSIGN TO "pb1168rg.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R1 PIC X(10).
       01 R2 PIC X(20).
       FD G RECORD CONTAINS 12 CHARACTERS.
       01 G1 PIC X(8).
       WORKING-STORAGE SECTION.
       01 ST  PIC XX.
       01 W10 PIC X(10) VALUE "XXXXXXXXXX".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "AAAAAAAAAA" TO R1
           WRITE R1
           MOVE ALL "B" TO R2
           WRITE R2
           MOVE ALL "C" TO R2
           WRITE R2
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           READ F AT END CONTINUE END-READ
           REWRITE R1 FROM W10
           DISPLAY "R1-ON-20=" ST
           READ F AT END CONTINUE END-READ
           MOVE ALL "D" TO R2
           REWRITE R2
           DISPLAY "R2-ON-20=" ST
           CLOSE F
           OPEN INPUT F
           READ F AT END CONTINUE END-READ
           READ F AT END CONTINUE END-READ
           DISPLAY "REC2=" R2
           READ F AT END CONTINUE END-READ
           DISPLAY "REC3=" R2
           CLOSE F
           OPEN OUTPUT G
           MOVE "GGGGGGGG" TO G1
           WRITE G1
           CLOSE G
           OPEN I-O G
           READ G AT END CONTINUE END-READ
           MOVE "HHHHHHHH" TO G1
           REWRITE G1
           DISPLAY "G1-ON-12=" ST
           CLOSE G
           OPEN INPUT G
           READ G AT END CONTINUE END-READ
           DISPLAY "GREC=" G1
           CLOSE G
           EXIT PROGRAM.
       END PROGRAM PB1168RS.
      *>--- test
      *> id: pb1190_varying_advancing_bounds
      *> rules: [GR-9.1.13.7-4, GR-14.9.51.4-14, GR-14.9.51.4-15, 1985-GR-VII.4.7.4-8, 1985-GR-VIII.4.6.4-12, 1985-GR-VIII.4.9.4-8, 1985-GR-IX.4.6.4-12, 1985-GR-IX.4.9.4-8]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB1190 -- a WRITE with an ADVANCING phrase on a RECORD
      *> VARYING ... DEPENDING file is bound by the VARYING clause like
      *> any other WRITE.
      *>   python scripts/spec/cite.py --check 14.9.51.4 "shall not be
      *>   larger than the largest or smaller than the smallest number
      *>   of bytes allowed by the RECORD IS VARYING clause"
      *>                                          -> OK  §2023:14.9.51.4 GR14
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the
      *>   execution of a WRITE statement is unsuccessful, the write
      *>   operation does not take place"         -> OK  §2023:14.9.51.4 GR15
      *> VF's records are 3 to 8 bytes and the DEPENDING item VL names
      *> each record's length (§2023:13.18.43.4 GR13a). VL = 9 is larger
      *> than 8 and VL = 2 smaller than 3, so both ADVANCING writes are
      *> unsuccessful with '44' and write nothing (GR14, GR15); the
      *> print-control arm used to skip the bound and write the whole
      *> 8-byte area with '00'. VL = 5 is inside the bounds, so the plain
      *> WRITE succeeds. VF is written with ADVANCING phrases, so it is a
      *> print file from its OPEN and that plain WRITE acts as AFTER
      *> ADVANCING 1 LINE (§1985:VII.4.7.4 GR16; kb/Work PB5201): it is
      *> not read back as data records. The two refused writes left
      *> nothing behind exactly when VF holds the same bytes as VG, a
      *> second print file that was only ever written by that one WRITE
      *> spelled AFTER ADVANCING 1 LINE. Both are read back a byte at a
      *> time and the counts compared (a refused write that reached the
      *> medium would make VF the longer).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1190VA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VF ASSIGN TO "pb1190va.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT VG ASSIGN TO "pb1190vb.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RA ASSIGN TO "pb1190va.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RB ASSIGN TO "pb1190vb.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD VF RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
             DEPENDING ON VL.
       01 VR PIC X(8).
       FD VG RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
             DEPENDING ON VL.
       01 VQ PIC X(8).
       FD RA.
       01 RA-REC PIC X.
       FD RB.
       01 RB-REC PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 VL PIC 99.
       01 NA PIC 99 VALUE 0.
       01 NB PIC 99 VALUE 0.
       01 EOF-A PIC X VALUE "N".
       01 EOF-B PIC X VALUE "N".
       01  NA-E PIC Z9.
       01  NB-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VF
           MOVE ALL "X" TO VR
           MOVE 9 TO VL
           WRITE VR AFTER ADVANCING 1 LINE
           DISPLAY "AFTER-VL9=" FS
           MOVE 2 TO VL
           WRITE VR BEFORE ADVANCING 1 LINE
           DISPLAY "BEFORE-VL2=" FS
           MOVE 5 TO VL
           WRITE VR
           DISPLAY "PLAIN-VL5=" FS
           CLOSE VF
           OPEN OUTPUT VG
           MOVE ALL "X" TO VQ
           MOVE 5 TO VL
           WRITE VQ AFTER ADVANCING 1 LINE
           CLOSE VG
           OPEN INPUT RA
           PERFORM UNTIL EOF-A = "Y"
               READ RA AT END MOVE "Y" TO EOF-A
                   NOT AT END ADD 1 TO NA
               END-READ
           END-PERFORM
           CLOSE RA
           OPEN INPUT RB
           PERFORM UNTIL EOF-B = "Y"
               READ RB AT END MOVE "Y" TO EOF-B
                   NOT AT END ADD 1 TO NB
               END-READ
           END-PERFORM
           CLOSE RB
           MOVE NA TO NA-E
           DISPLAY "BYTES-VF=" NA-E
           MOVE NB TO NB-E
           DISPLAY "BYTES-VG=" NB-E
           IF NA = NB AND NA > 0
               DISPLAY "SAME-BYTES"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           EXIT PROGRAM.
       END PROGRAM PB1190VA.
