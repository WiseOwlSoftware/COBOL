      *>--- conformance-case
      *> id: 2002-FMT-14_8_23_1-2
      *> rules: [2002-FMT-14.8.23.1, 2014-FMT-14.9.23.1, FMT-14.9.24.2,
      *>    2002-GR-8.1.4-p2, 2014-GR-8.1.4-p2, GR-8.1.5-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.23.1, MERGE, two arms: COLLATING SEQUENCE IS
      *> alphabet-name-1 alphabet-name-2, and "{ file-name-3 }"
      *> repeated, so three USING files. The program collating
      *> sequence is an alphabet of literals that puts C before B and
      *> A; the statement's first alphabet-name, STANDARD-1, decides
      *> for the alphanumeric key, so the order is A, B, C and D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGTHREE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV-SEQ.
       SPECIAL-NAMES.
           ALPHABET REV-SEQ IS "C" "B" "A"
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT I1 ASSIGN TO "mrgthr1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT I2 ASSIGN TO "mrgthr2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT I3 ASSIGN TO "mrgthr3.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "mrgthr.srt".
       DATA DIVISION.
       FILE SECTION.
       FD I1.
       01 I1-R PIC X.
       FD I2.
       01 I2-R PIC X.
       FD I3.
       01 I3-R PIC X.
       SD SW.
       01 SW-R PIC X.
       WORKING-STORAGE SECTION.
       01 EOF-SW PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT I1
           MOVE "A" TO I1-R
           WRITE I1-R
           MOVE "D" TO I1-R
           WRITE I1-R
           CLOSE I1
           OPEN OUTPUT I2
           MOVE "B" TO I2-R
           WRITE I2-R
           CLOSE I2
           OPEN OUTPUT I3
           MOVE "C" TO I3-R
           WRITE I3-R
           CLOSE I3
           DISPLAY "STANDARD-1"
           MERGE SW ON ASCENDING KEY SW-R
               COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ
               USING I1 I2 I3
               OUTPUT PROCEDURE IS OUT-P
           STOP RUN.
       OUT-P.
           MOVE "N" TO EOF-SW
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SW
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY "  " SW-R
               END-RETURN
           END-PERFORM.
