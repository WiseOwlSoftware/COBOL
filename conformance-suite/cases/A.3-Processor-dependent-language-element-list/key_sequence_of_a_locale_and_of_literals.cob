      *>--- conformance-case
      *> id: key_sequence_of_a_locale_and_of_literals
      *> rules: [DOC-A.3-41, 2014-DOC-A.3-35, DOC-A.3-42]
      *> accept: {from: 2014}
      *> requires: [A.3-32, A.3-41, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:A.3 item 41: a collating sequence for the primary and
      *> the alternate keys of an indexed file, of an alphabet defined
      *> with the LOCALE phrase or with literals. F and G hold the
      *> records i/A, I/B. The primary key has the alphabet of L1 in F
      *> and of L2 in G; the harness promises that the locales put i
      *> and I in opposite orders, and LOCALE-COMPARE gives each. The
      *> alternate key has the alphabet "C" "B" "A": B, then A.
      *> Fails if a key is in the order of another sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KEYLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS LOCALE L1
           ALPHABET AL2 IS LOCALE L2
           ALPHABET REV IS "C" "B" "A"
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-COLLATE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "KEYLOC1"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-P
               ALTERNATE RECORD KEY IS F-A
               COLLATING SEQUENCE OF F-P IS AL1
               COLLATING SEQUENCE OF F-A IS REV.
           SELECT G ASSIGN TO "KEYLOC2"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS G-P
               ALTERNATE RECORD KEY IS G-A
               COLLATING SEQUENCE OF G-P IS AL2
               COLLATING SEQUENCE OF G-A IS REV.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R.
           05  F-P PIC X.
           05  F-A PIC X.
       FD  G.
       01  G-R.
           05  G-P PIC X.
           05  G-A PIC X.
       WORKING-STORAGE SECTION.
       01  W1 PIC X VALUE "I".
       01  W2 PIC X VALUE "I".
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION LOCALE-COMPARE ("i" "I" L1) = "<"
               MOVE "i" TO W1 END-IF
           IF FUNCTION LOCALE-COMPARE ("i" "I" L2) = "<"
               MOVE "i" TO W2 END-IF
           IF W1 NOT = W2 DISPLAY "THE LOCALES DIFFER"
           ELSE DISPLAY "THE LOCALES AGREE" END-IF
           OPEN OUTPUT F G
           MOVE "iA" TO F-R
           WRITE F-R INVALID KEY DISPLAY "INVALID" END-WRITE
           MOVE "IB" TO F-R
           WRITE F-R INVALID KEY DISPLAY "INVALID" END-WRITE
           MOVE "iA" TO G-R
           WRITE G-R INVALID KEY DISPLAY "INVALID" END-WRITE
           MOVE "IB" TO G-R
           WRITE G-R INVALID KEY DISPLAY "INVALID" END-WRITE
           CLOSE F G
           OPEN INPUT F G
           READ F NEXT RECORD AT END DISPLAY "END" END-READ
           IF F-P = W1 DISPLAY "F IN THE ORDER OF L1"
           ELSE DISPLAY "F IN ANOTHER ORDER" END-IF
           READ G NEXT RECORD AT END DISPLAY "END" END-READ
           IF G-P = W2 DISPLAY "G IN THE ORDER OF L2"
           ELSE DISPLAY "G IN ANOTHER ORDER" END-IF
           MOVE "C" TO F-A
           START F KEY IS GREATER THAN F-A
               INVALID KEY DISPLAY "INVALID" END-START
           READ F NEXT RECORD AT END DISPLAY "END" END-READ
           DISPLAY "ALTERNATE " F-A
           READ F NEXT RECORD AT END DISPLAY "END" END-READ
           DISPLAY "ALTERNATE " F-A
           CLOSE F G
           STOP RUN.
