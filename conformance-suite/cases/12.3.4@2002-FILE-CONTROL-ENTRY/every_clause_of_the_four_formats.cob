      *>--- conformance-case
      *> id: every_clause_of_the_four_formats
      *> rules: [2002-FMT-12.3.4.1, 2002-FMT-12.3.4.10.1,
      *>    2002-FMT-12.3.4.8.1]
      *> accept: [2002]
      *> requires: [A.3-40, A.4.7, padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.1: the four formats of the file control
      *> entry, indexed, relative, sequential and sort-merge, each
      *> with its clauses, in an order other than the one printed,
      *> which §2002:12.3.4.2 allows. The USING phrase of ASSIGN
      *> and the RECORD DELIMITER clause are left out: which of
      *> their forms are allowed is the implementor's.
      *> PADDING CHARACTER (§2002:12.3.4.10.1) is written with a
      *> literal and with a data-name; ORGANIZATION also with
      *> SEQUENTIAL alone, LOCK ON RECORDS
      *> also without MULTIPLE. The entry of SQ2 has none of the
      *> optional words TO, MODE, IS, WITH, CHARACTER, OTHER and
      *> FILE.
      *> IX: written K003, K001, K002; read in key order, then by
      *> each alternate key: ALT1 is K001's, CC and DD joined are
      *> K003's.
      *> RL: records 2 and 5; 5 is found, 3 is not (23).
      *> SQ, SQ2, SQ3: read back what was written, 10 at the end.
      *> SF: sorted ascending in the sequence STANDARD-1.
      *> Fails if a clause of a format is refused or is taken for
      *> one of another file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FC4FORM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS A1.
       SPECIAL-NAMES.
           ALPHABET A1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL IX ASSIGN TO "FC4IX.DAT"
               ACCESS MODE IS DYNAMIC
               ALTERNATE RECORD KEY IS IX-ALT WITH DUPLICATES
               ALTERNATE RECORD KEY IS IX-SPL SOURCE IS IX-A IX-B
               COLLATING SEQUENCE IS A1
               COLLATING SEQUENCE OF IX-ALT IS A1
               FILE STATUS IS FS-IX
               LOCK MODE IS AUTOMATIC WITH LOCK ON MULTIPLE RECORDS
               ORGANIZATION IS INDEXED
               RECORD KEY IS IX-KEY
               RESERVE 2 AREAS
               SHARING WITH READ ONLY.
           SELECT RL ASSIGN TO "FC4RL.DAT"
               ACCESS MODE IS RANDOM
               FILE STATUS IS FS-RL
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORD
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RL-K
               RESERVE 1 AREA
               SHARING WITH NO OTHER.
           SELECT SQ ASSIGN TO "FC4SQ.DAT"
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS-SQ
               LOCK MODE IS MANUAL WITH LOCK ON RECORDS
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS "*"
               RESERVE 3
               SHARING WITH ALL OTHER.
           SELECT SQ2 ASSIGN "FC4S2.DAT"
               ACCESS SEQUENTIAL
               LOCK MANUAL LOCK ON RECORD
               PADDING PAD-CH
               SHARING ALL
               STATUS FS-SQ2.
           SELECT SQ3 ASSIGN TO "FC4S3.DAT"
               SEQUENTIAL.
           SELECT SF ASSIGN TO "FC4SF.TMP"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  IX.
       01  IX-REC.
           05 IX-KEY   PIC X(4).
           05 IX-ALT   PIC X(4).
           05 IX-A     PIC X(2).
           05 IX-B     PIC X(2).
       FD  RL.
       01  RL-REC      PIC X(8).
       FD  SQ.
       01  SQ-REC      PIC X(8).
       FD  SQ2.
       01  SQ2-REC     PIC X(8).
       FD  SQ3.
       01  SQ3-REC     PIC X(8).
       SD  SF.
       01  SF-REC      PIC X(8).
       WORKING-STORAGE SECTION.
       01  FS-IX       PIC XX.
       01  FS-RL       PIC XX.
       01  FS-SQ       PIC XX.
       01  FS-SQ2      PIC XX VALUE SPACES.
       01  RL-K        PIC 9(4).
       01  PAD-CH      PIC X VALUE "#".
       01  EOF         PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
      *> Format 1 (indexed)
           OPEN OUTPUT IX.
           MOVE "K003ALT2CCDD" TO IX-REC. WRITE IX-REC.
           MOVE "K001ALT1AABB" TO IX-REC. WRITE IX-REC.
           MOVE "K002ALT2EEFF" TO IX-REC. WRITE IX-REC.
           DISPLAY "IX WRITE " FS-IX.
           CLOSE IX.
           OPEN INPUT IX.
           MOVE "N" TO EOF.
           PERFORM UNTIL EOF = "Y"
               READ IX NEXT RECORD
                   AT END MOVE "Y" TO EOF
                   NOT AT END DISPLAY "IX " IX-REC
               END-READ
           END-PERFORM.
           MOVE "ALT1" TO IX-ALT.
           READ IX KEY IS IX-ALT
               INVALID KEY DISPLAY "IX ALT INVALID"
               NOT INVALID KEY DISPLAY "IX ALT " IX-KEY
           END-READ.
           MOVE "CC" TO IX-A. MOVE "DD" TO IX-B.
           READ IX KEY IS IX-SPL
               INVALID KEY DISPLAY "IX SPL INVALID"
               NOT INVALID KEY DISPLAY "IX SPL " IX-KEY
           END-READ.
           CLOSE IX.
      *> Format 2 (relative)
           OPEN OUTPUT RL.
           MOVE 2 TO RL-K. MOVE "TWO" TO RL-REC. WRITE RL-REC.
           MOVE 5 TO RL-K. MOVE "FIVE" TO RL-REC. WRITE RL-REC.
           DISPLAY "RL WRITE " FS-RL.
           CLOSE RL.
           OPEN INPUT RL.
           MOVE 5 TO RL-K.
           READ RL INVALID KEY DISPLAY "RL 5 INVALID".
           DISPLAY "RL 5 " FS-RL " " RL-REC.
           MOVE 3 TO RL-K.
           READ RL INVALID KEY DISPLAY "RL 3 INVALID " FS-RL.
           CLOSE RL.
      *> Format 3 (sequential)
           OPEN OUTPUT SQ.
           MOVE "ALPHA" TO SQ-REC. WRITE SQ-REC.
           MOVE "BETA" TO SQ-REC. WRITE SQ-REC.
           CLOSE SQ.
           OPEN INPUT SQ.
           MOVE "N" TO EOF.
           PERFORM UNTIL EOF = "Y"
               READ SQ
                   AT END MOVE "Y" TO EOF DISPLAY "SQ END " FS-SQ
                   NOT AT END DISPLAY "SQ " SQ-REC
               END-READ
           END-PERFORM.
           CLOSE SQ.
           OPEN OUTPUT SQ2.
           MOVE "GAMMA" TO SQ2-REC. WRITE SQ2-REC.
           CLOSE SQ2.
           OPEN INPUT SQ2.
           READ SQ2 AT END DISPLAY "SQ2 EMPTY".
           DISPLAY "SQ2 " FS-SQ2 " " SQ2-REC.
           CLOSE SQ2.
           OPEN OUTPUT SQ3.
           MOVE "DELTA" TO SQ3-REC. WRITE SQ3-REC.
           CLOSE SQ3.
           OPEN INPUT SQ3.
           READ SQ3 AT END DISPLAY "SQ3 EMPTY".
           DISPLAY "SQ3 " SQ3-REC.
           CLOSE SQ3.
      *> Format 4 (sort-merge)
           SORT SF ON ASCENDING KEY SF-REC
               INPUT PROCEDURE IS REL-P
               OUTPUT PROCEDURE IS RET-P.
           STOP RUN.
       REL-P.
           MOVE "PEAR" TO SF-REC. RELEASE SF-REC.
           MOVE "APPLE" TO SF-REC. RELEASE SF-REC.
           MOVE "FIG" TO SF-REC. RELEASE SF-REC.
       RET-P.
           MOVE "N" TO EOF.
           PERFORM UNTIL EOF = "Y"
               RETURN SF
                   AT END MOVE "Y" TO EOF
                   NOT AT END DISPLAY "SF " SF-REC
               END-RETURN
           END-PERFORM.
