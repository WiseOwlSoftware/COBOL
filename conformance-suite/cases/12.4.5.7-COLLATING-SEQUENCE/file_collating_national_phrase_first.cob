      *>--- conformance-case
      *> id: file_collating_national_phrase_first
      *> rules: [FMT-12.4.5.7.2, 2014-FMT-12.4.4.6.1,
      *>    2002-FMT-12.3.4.6.1, SR-12.3.7.3-14, 2014-SR-12.3.6.2-14,
      *>    2002-SR-12.2.6.2-14]
      *> accept: {from: 2002}
      *> requires: [A.3-41]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.7.2 format 1 (§2014:12.4.4.6.1, §2002:12.3.4.6.1):
      *> the phrases FOR ALPHANUMERIC and FOR NATIONAL stand between
      *> choice indicators, so either may come first, and COLLATING, FOR
      *> and IS are optional words. F1 writes every word and F2 none of
      *> the optional ones; both write the NATIONAL phrase first.
      *> Both alphabets give C, B, A. NREV governs the national prime
      *> key, AREV the alphanumeric alternate key. The records are
      *> (prime, alternate) A B, B C and C A, so by the prime key the
      *> primes are C B A, and by the alternate key, C B A, they are
      *> B A C.
      *> Fails if the phrases are taken in the printed order alone, if
      *> FOR or IS is asked for, or if one of the two is ignored: the
      *> native order gives A B C and C A B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCOLNATF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AREV IS "CBA"
           ALPHABET NREV FOR NATIONAL IS N"CBA".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FCOLNAT1.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS P1
               ALTERNATE RECORD KEY IS A1
               COLLATING SEQUENCE FOR NATIONAL IS NREV
                   FOR ALPHANUMERIC IS AREV.
           SELECT F2 ASSIGN TO "FCOLNAT2.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS P2
               ALTERNATE RECORD KEY IS A2
               SEQUENCE NATIONAL NREV ALPHANUMERIC AREV.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
           05  P1 PIC N USAGE NATIONAL.
           05  A1 PIC X.
           05  T1 PIC X.
       FD  F2.
       01  R2.
           05  P2 PIC N USAGE NATIONAL.
           05  A2 PIC X.
           05  T2 PIC X.
       WORKING-STORAGE SECTION.
       01  TAGS PIC X(3).
       01  I PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           MOVE N"A" TO P1 P2
           MOVE "B" TO A1 A2
           MOVE "A" TO T1 T2
           PERFORM PUT-P
           MOVE N"B" TO P1 P2
           MOVE "C" TO A1 A2
           MOVE "B" TO T1 T2
           PERFORM PUT-P
           MOVE N"C" TO P1 P2
           MOVE "A" TO A1 A2
           MOVE "C" TO T1 T2
           PERFORM PUT-P
           CLOSE F1 F2
           OPEN INPUT F1 F2
           PERFORM GET-1
           DISPLAY "F1 PRIME " TAGS
           MOVE "C" TO A1
           START F1 KEY IS EQUAL TO A1
               INVALID KEY DISPLAY "START F1 ?"
           END-START
           PERFORM GET-1
           DISPLAY "F1 ALTERNATE " TAGS
           PERFORM GET-2
           DISPLAY "F2 PRIME " TAGS
           MOVE "C" TO A2
           START F2 KEY IS EQUAL TO A2
               INVALID KEY DISPLAY "START F2 ?"
           END-START
           PERFORM GET-2
           DISPLAY "F2 ALTERNATE " TAGS
           CLOSE F1 F2
           STOP RUN.
       PUT-P.
           WRITE R1 INVALID KEY DISPLAY "R1 ?" END-WRITE
           WRITE R2 INVALID KEY DISPLAY "R2 ?" END-WRITE.
       GET-1.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               READ F1 NEXT RECORD AT END MOVE "?" TO T1 END-READ
               MOVE T1 TO TAGS (I:1)
           END-PERFORM.
       GET-2.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               READ F2 NEXT RECORD AT END MOVE "?" TO T2 END-READ
               MOVE T2 TO TAGS (I:1)
           END-PERFORM.
