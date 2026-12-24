      *>--- conformance-case
      *> id: suite14_release_shorter_record
      *> rules: [GR-14.9.32.4-6, 2014-GR-14.9.30.3-6,
      *>     2014-GR-13.18.33.3-3, 2014-GR-13.4.5-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.32.4 GR6 is the same rule in 2023. Only the bytes
      *> within record-name-1 are shown; the others are undefined.
      *> Fails if one of those is lost or a longer record is cut.
      *> A sort file with a record description of four characters, A, and
      *> one of ten, B. The two describe the same area (§2014:13.18.33.3
      *> GR3), so A shows the first four characters stored through B.
      *> A RELEASE of A gives the sort operation the four characters of
      *> A. If more are released, their content is undefined
      *> (§2014:14.9.30.3 GR6, §2023:14.9.32.4 GR6), so for these records
      *> only the first four are shown. The record released through B is
      *> shown whole.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RLSH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "s14rls.tmp".
           SELECT OU ASSIGN TO "s14rls.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  A.
           05  AK PIC X(4).
       01  B      PIC X(10).
       FD  OU.
       01  OU-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  E PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           SORT SW ON ASCENDING KEY AK INPUT PROCEDURE IS FEED
               GIVING OU.
           OPEN INPUT OU.
           READ OU AT END MOVE "Y" TO E.
           DISPLAY "1 [" OU-REC (1:4) "]".
           READ OU AT END MOVE "Y" TO E.
           DISPLAY "2 [" OU-REC (1:4) "]".
           READ OU AT END MOVE "Y" TO E.
           DISPLAY "3 [" OU-REC "] " E.
           CLOSE OU.
           STOP RUN.
       FEED SECTION.
       FEED-P.
           MOVE "BBBBYYYYYY" TO B.
           DISPLAY "A [" A "]".
           RELEASE A.
           MOVE "DDDDDDDDDD" TO B.
           RELEASE B.
           MOVE "AAAA" TO A.
           RELEASE A.
