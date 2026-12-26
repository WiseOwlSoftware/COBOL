      *>--- conformance-case
      *> id: pb7695_national_literal_key_sequence
      *> rules: [GR-12.4.5.7.4-1, GR-12.4.5.7.4-3, GR-12.4.5.7.4-6,
      *>    GR-12.4.5.12.4-1, GR-8.1.5-p1, GR-8.1.5-p2,
      *>    2014-GR-9.1.6-p1, 2014-DOC-A.3-35, 2014-DOC-A.3-36,
      *>    2014-FMT-12.4.4.1, 2014-GR-12.4.4.6.3-1,
      *>    2014-GR-12.4.4.6.3-3, 2014-SR-12.4.4.6.2-2,
      *>    2014-SR-12.4.4.6.2-7, DOC-A.3-41, DOC-A.3-42,
      *>    2014-GR-12.4.4.11.3-1, 2002-GR-12.3.4.12.3-1, GR-14.9.41.4-17, 2002-FMT-12.3.4.6.1, 2014-FMT-12.4.4.6.1,
      *>    2002-GR-8.1.4-p1, 2014-GR-8.1.4-p1, 2002-GR-8.1.4-p2,
      *>    2014-GR-8.1.4-p2, 2002-GR-14.8.37.3-17,
      *>    2014-GR-14.9.37.3-17, 2002-GR-14.8.37.3-18,
      *>    2014-GR-14.9.37.3-18, GR-14.9.41.4-18]
      *> accept: {from: 2002}
      *> requires: [A.3-31, A.3-32, A.3-39, A.3-41]
      *> source-format: fixed
      *>---
      *> kb/Work PB7695. §2023:12.4.5.7.4 GR3 - "A national collating
      *> sequence referenced by alphabet-name-2 applies to any record
      *> keys of class national, whether primary or alternate, not
      *> specified in a key-level format of another COLLATING SEQUENCE
      *> clause". GR6 - "Alphabet-name-3 applies to record keys
      *> identified by data-name-1 or record-key-name-1." The same
      *> rules are §2002:12.3.4.6.3 GR3 and GR6.
      *> NREV puts Z first, M second, A and B (ALSO) together third,
      *> then C and the space, every character of a key. NDIG puts
      *> 9 first and 0 last. Neither is the native national order.
      *> WRITE: record 3 repeats the DK of record 1, which WITH
      *> DUPLICATES allows ('02'). Record 6 (BA) equals record 3 (AA)
      *> in the prime key and record 7 (BM) equals record 5 (AM) in AK:
      *> "The equality or inequality is based on the collating sequence
      *> used for the file according to the rules for a relation
      *> condition" (§2023:12.4.5.12.4 GR1), so each is '22'.
      *> PRIME: ZZ ZM MZ AA CA is 5 4 2 3 1. ALTERNATE: ZC MA AZ AM CC
      *> is 3 1 2 5 4. KEY-LEVEL, by NDIG: 91 19 10 10 01 is 2 4 1 3 5.
      *> The native order would give 3 1 2 4 5, 5 2 4 1 3 and 5 1 3 4
      *> 2.
      *> READ BB finds AA; READ AC finds nothing ('23'). The partial
      *> keys of one position: the first key greater than M is AA, the
      *> last less than A is MZ, none equals a space. DELETE BB removes
      *> AA.
      *> CONFLICT: "Each collating sequence is a fixed file attribute"
      *> (GR1), so opening the file with a description whose keys take
      *> the native sequence is the file attribute conflict condition,
      *> '39', where the implementor validates this attribute, and the
      *> OPEN is successful where it does not (§2023:14.9.27.4 GR10):
      *> one line stands for both.
      *> The USE procedure of NATF ends the run unit after '39'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7695NL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NREV FOR NATIONAL IS N"Z" N"M" N"A" ALSO N"B"
             N"C" N" "
           ALPHABET NDIG FOR NATIONAL IS N"9876543210".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb7695nl.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK
               ALTERNATE RECORD KEY IS AK
               ALTERNATE RECORD KEY IS DK WITH DUPLICATES
               COLLATING SEQUENCE FOR NATIONAL IS NREV
               COLLATING SEQUENCE OF DK IS NDIG
               FILE STATUS IS FS.
           SELECT NATF ASSIGN TO "pb7695nl.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK2
               ALTERNATE RECORD KEY IS AK2
               ALTERNATE RECORD KEY IS DK2 WITH DUPLICATES
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 PK      PIC N(2).
          05 AK      PIC N(2).
          05 DK      PIC N(2).
          05 TAG     PIC X.
       FD NATF.
       01 NAT-REC.
          05 PK2     PIC N(2).
          05 AK2     PIC N(2).
          05 DK2     PIC N(2).
          05 TAG2    PIC X.
       WORKING-STORAGE SECTION.
       01 FS         PIC XX.
       01 TAGS       PIC X(10).
       01 P          PIC 99.
       01 W-TAG      PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NATF-S SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON NATF.
       NATF-P.
           IF FS = "39"
             DISPLAY "CONFLICT 39 OR 00"
           ELSE
             DISPLAY "CONFLICT " FS
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT IXF
           DISPLAY "OPEN " FS
           MOVE N"CA" TO PK MOVE N"MA" TO AK MOVE N"10" TO DK
           MOVE "1" TO TAG PERFORM PUT
           MOVE N"MZ" TO PK MOVE N"AZ" TO AK MOVE N"91" TO DK
           MOVE "2" TO TAG PERFORM PUT
           MOVE N"AA" TO PK MOVE N"ZC" TO AK MOVE N"10" TO DK
           MOVE "3" TO TAG PERFORM PUT
           MOVE N"ZM" TO PK MOVE N"CC" TO AK MOVE N"19" TO DK
           MOVE "4" TO TAG PERFORM PUT
           MOVE N"ZZ" TO PK MOVE N"AM" TO AK MOVE N"01" TO DK
           MOVE "5" TO TAG PERFORM PUT
           MOVE N"BA" TO PK MOVE N"ZZ" TO AK MOVE N"00" TO DK
           MOVE "6" TO TAG PERFORM PUT
           MOVE N"CC" TO PK MOVE N"BM" TO AK MOVE N"00" TO DK
           MOVE "7" TO TAG PERFORM PUT
           CLOSE IXF
           OPEN I-O IXF
           PERFORM WALK
           DISPLAY "PRIME " TAGS
           MOVE N"ZZ" TO AK
           START IXF KEY IS NOT LESS THAN AK
           PERFORM WALK
           DISPLAY "ALTERNATE " TAGS
           MOVE N"99" TO DK
           START IXF KEY IS NOT LESS THAN DK
           PERFORM WALK
           DISPLAY "KEY-LEVEL " TAGS
           MOVE N"BB" TO PK
           READ IXF INVALID KEY DISPLAY "INVALID"
             NOT INVALID KEY DISPLAY "READ BB " TAG " " FS
           END-READ
           MOVE N"AC" TO PK
           READ IXF INVALID KEY DISPLAY "INVALID " FS
             NOT INVALID KEY DISPLAY "READ AC " TAG " " FS
           END-READ
           MOVE N"M " TO PK
           START IXF KEY IS GREATER THAN PK WITH LENGTH 1
             INVALID KEY DISPLAY "INVALID " FS
           END-START
           PERFORM WALK
           DISPLAY "GREATER M " TAGS
           MOVE N"A " TO PK
           START IXF KEY IS LESS THAN PK WITH LENGTH 1
           READ IXF NEXT
           DISPLAY "LESS A " TAG
           MOVE N"  " TO PK
           START IXF KEY IS EQUAL TO PK WITH LENGTH 1
             INVALID KEY DISPLAY "INVALID " FS
           END-START
           START IXF FIRST
           READ IXF NEXT
           DISPLAY "FIRST " TAG
           MOVE N"BB" TO PK
           DELETE IXF
           DISPLAY "DELETE BB " FS
           MOVE N"AA" TO PK
           READ IXF INVALID KEY DISPLAY "INVALID " FS
           END-READ
           CLOSE IXF
           OPEN INPUT NATF
           IF FS = "00"
             DISPLAY "CONFLICT 39 OR 00"
           ELSE
             DISPLAY "CONFLICT " FS
           END-IF
           STOP RUN.
       PUT.
           MOVE TAG TO W-TAG
           WRITE IX-REC
             INVALID KEY DISPLAY "WRITE " W-TAG " INVALID " FS
             NOT INVALID KEY DISPLAY "WRITE " W-TAG " " FS
           END-WRITE.
       WALK.
           MOVE SPACES TO TAGS
           MOVE 1 TO P
           PERFORM UNTIL P > 10
             READ IXF NEXT
               AT END EXIT PERFORM
               NOT AT END MOVE TAG TO TAGS(P:1)
             END-READ
             ADD 1 TO P
           END-PERFORM.
