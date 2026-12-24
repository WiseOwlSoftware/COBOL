      *>--- conformance-case
      *> id: pb7695_national_locale_key_sequence
      *> rules: [GR-12.4.5.7.4-2, GR-12.4.5.7.4-3,
      *>    GR-12.4.5.12.4-2, 2014-DOC-A.3-36, 2014-FMT-12.3.6.1,
      *>    2014-GR-12.4.4.6.3-3, 2014-SR-12.4.4.11.2-5,
      *>    2014-SR-12.4.4.5.2-6, DOC-A.3-41, DOC-A.3-42]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-40, A.3-41, A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7695. COLLATING SEQUENCE IS REV NLOC:
      *> alphabet-name-1 orders the key of class alphanumeric and
      *> alphabet-name-2 the key of class national (§2023:12.4.5.7.4
      *> GR2 and GR3, §2002:12.3.4.6.3 GR2 and GR3). NLOC is the
      *> sequence of a locale (§2023:12.3.7.4 GR7e), and NK is the
      *> concatenation of S1 and S2 in that order (§2023:12.4.5.12.4
      *> GR2), which the record holds apart and in the other order.
      *> The locale's order (ISO/IEC 14651, English): letters first,
      *> then accents, then case, lower case before upper case, and
      *> trailing spaces do not count. PRIME: ab aB Ab B bA éa eb is 5
      *> 3 2 4 1 7 6. By code it would be 2 4 3 5 1 6 7.
      *> ALTERNATE by REV (Z M A, then the native order): 3 1 2 4 5 6
      *> 7.
      *> READ aB finds record 3 and READ AB nothing ('23'): a
      *> difference of case is a difference. START with LENGTH 1
      *> compares the first national character: the first record
      *> greater than a and the first equal to A are both Ab; the first
      *> not less than E is éa, whose accent weighs more than a case;
      *> none is not less than f, the invalid key condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7695LS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" "M" "A"
           ALPHABET NLOC FOR NATIONAL IS LOCALE EN
           LOCALE EN IS "en-US".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb7695ls.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS NK SOURCE IS S1 S2
               ALTERNATE RECORD KEY IS XA
               COLLATING SEQUENCE IS REV NLOC
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 S2      PIC N.
          05 XA      PIC X.
          05 S1      PIC N.
          05 TAG     PIC 9.
       WORKING-STORAGE SECTION.
       01 FS         PIC XX.
       01 TAGS       PIC X(10).
       01 P          PIC 99.
       01 KEYS.
          05 FILLER  PIC N(2) VALUE N"bA".
          05 FILLER  PIC N(2) VALUE N"Ab".
          05 FILLER  PIC N(2) VALUE N"aB".
          05 FILLER  PIC N(2) VALUE N"B ".
          05 FILLER  PIC N(2) VALUE N"ab".
          05 FILLER  PIC N(2) VALUE N"eb".
          05 FILLER  PIC N(2) VALUE N"éa".
       01 KEY-T REDEFINES KEYS.
          05 KE OCCURS 7.
             10 K1   PIC N.
             10 K2   PIC N.
       01 XAS        PIC X(7) VALUE "MAZBCDE".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IXF
           PERFORM VARYING P FROM 1 BY 1 UNTIL P > 7
             MOVE K1(P) TO S1
             MOVE K2(P) TO S2
             MOVE XAS(P:1) TO XA
             MOVE P TO TAG
             WRITE IX-REC
               INVALID KEY DISPLAY "WRITE " P " INVALID " FS
             END-WRITE
           END-PERFORM
           CLOSE IXF
           OPEN I-O IXF
           PERFORM WALK
           DISPLAY "PRIME " TAGS
           MOVE "Z" TO XA
           START IXF KEY IS NOT LESS THAN XA
           PERFORM WALK
           DISPLAY "ALTERNATE " TAGS
           MOVE N"a" TO S1
           MOVE N"B" TO S2
           READ IXF INVALID KEY DISPLAY "INVALID " FS
             NOT INVALID KEY DISPLAY "READ aB " TAG
           END-READ
           MOVE N"A" TO S1
           READ IXF INVALID KEY DISPLAY "INVALID " FS
             NOT INVALID KEY DISPLAY "READ AB " TAG
           END-READ
           MOVE N"a" TO S1
           START IXF KEY IS GREATER THAN NK WITH LENGTH 1
           PERFORM WALK
           DISPLAY "GREATER a " TAGS
           MOVE N"A" TO S1
           START IXF KEY IS EQUAL TO NK WITH LENGTH 1
           PERFORM WALK
           DISPLAY "EQUAL A " TAGS
           MOVE N"E" TO S1
           START IXF KEY IS NOT LESS THAN NK WITH LENGTH 1
           PERFORM WALK
           DISPLAY "NOT LESS E " TAGS
           MOVE N"f" TO S1
           START IXF KEY IS NOT LESS THAN NK WITH LENGTH 1
             INVALID KEY DISPLAY "START f INVALID " FS
           END-START
           CLOSE IXF
           STOP RUN.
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
