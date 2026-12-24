*>--- conformance-case
*> id: pb7720_giving_open_conflict_other_file_written
*> rules: [GR-14.9.24.4-12, GR-14.9.40.4-15, 2014-GR-14.9.23.3-12]
*> accept: {from: 2002}
*> requires: [A.4.7]
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7720GV.
      *> GIVING G1 G2 where the implicit OPEN of G1 is refused '61' (another connector has the
      *> physical file open; 9.1.13.9 1) e)).  '61' is nonfatal.
      *>
      *> MERGE, 14.9.24.4 GR12: "all the merged records are written on each file".  a): "If a
      *> nonfatal exception condition exists as a result of the implicit OPEN", the file
      *> connector "is processed as if the exception did not exist"; b): a WRITE exception
      *> with a USE procedure that completes normally, "the MERGE continues execution".  So G1
      *> is attempted for each of the three records ('48'), is closed ('42'), and G2
      *> receives every record.
      *>
      *> SORT, 14.9.40.4 GR15: "If a nonfatal exception condition exists for file-name-3 as a
      *> result of the implicit OPEN during file initiation, and there is an applicable USE
      *> procedure that completes normally, or no applicable USE procedure is available, the
      *> SORT statement continues": with the USE procedure (G1) and without one (G3), and in
      *> both G2 receives every record.  The same text is 2002 14.8.23.3 GR12 and 14.8.36.3
      *> GR14, and 2014 14.9.23.3 GR12 and 14.9.36.3 GR15.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb7720w.tmp".
           SELECT I1 ASSIGN TO "pb7720i1.dat".
           SELECT I2 ASSIGN TO "pb7720i2.dat".
           SELECT G1 ASSIGN TO "pb7720g1.dat" FILE STATUS IS S1.
           SELECT G3 ASSIGN TO "pb7720g1.dat" FILE STATUS IS S3.
           SELECT H1 ASSIGN TO "pb7720g1.dat"
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS IS HS.
           SELECT G2 ASSIGN TO "pb7720g2.dat" FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X(3).
       FD I1.
       01 R1 PIC X(3).
       FD I2.
       01 R2 PIC X(3).
       FD G1.
       01 RG1 PIC X(3).
       FD G3.
       01 RG3 PIC X(3).
       FD H1.
       01 HREC PIC X(3).
       FD G2.
       01 RG2 PIC X(3).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       01 S3 PIC XX.
       01 HS PIC XX.
       01 E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON G1.
       D1-P.
           DISPLAY "USE G1=" S1.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT I1.
           MOVE "AAA" TO R1. WRITE R1.
           MOVE "CCC" TO R1. WRITE R1.
           CLOSE I1.
           OPEN OUTPUT I2.
           MOVE "BBB" TO R2. WRITE R2.
           CLOSE I2.
           OPEN OUTPUT H1.
           CLOSE H1.
           OPEN INPUT SHARING WITH ALL OTHER H1.
           DISPLAY "H=" HS.
           MERGE SW ASCENDING KEY SR USING I1 I2 GIVING G1 G2.
           DISPLAY "MERGED G1=" S1.
           PERFORM SHOW-G2.
           SORT SW ON DESCENDING KEY SR USING I1 I2 GIVING G1 G2.
           DISPLAY "SORTED G1=" S1.
           PERFORM SHOW-G2.
           SORT SW ON ASCENDING KEY SR USING I1 I2 GIVING G3 G2.
           DISPLAY "SORTED G3=" S3.
           PERFORM SHOW-G2.
           STOP RUN.
       SHOW-G2.
           MOVE "N" TO E.
           OPEN INPUT G2.
           DISPLAY "G2 OPEN=" S2.
           PERFORM UNTIL E = "Y"
               READ G2
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY "G2=" RG2
               END-READ
           END-PERFORM.
           CLOSE G2.
