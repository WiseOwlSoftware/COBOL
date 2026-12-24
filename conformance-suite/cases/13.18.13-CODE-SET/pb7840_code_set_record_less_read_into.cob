      *>--- conformance-case
      *> id: pb7840_code_set_record_less_read_into
      *> rules: [GR-14.9.30.4-6, GR-13.18.13.4-2, 2014-GR-13.18.13.3-2]
      *> accept: {from: 2002}
      *> requires: [A.1-184-ebcdic, A.3-27, A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 14.9.30.4 GR6 (2014 14.9.29.3 GR6, 2002 14.8.29.3 GR5): "If there is no record description
      *> entry in the file description entry, the READ statement with the INTO phrase proceeds as though there were one
      *> record description entry describing an alphanumeric group item of the maximum size established by the RECORD
      *> clause". 13.18.13.4 GR4 names the FROM phrase of a WRITE or REWRITE statement and no INTO phrase, so the record
      *> read is converted as that alphanumeric group item, whole, whatever the INTO item's own usages are. The medium
      *> holds the EBCDIC letters A B C D E (X'C1' to X'C5'); the binary item of W2 receives the bytes of BCDE.
      *> Why it can fail: the INTO item's description used for the conversion, which would leave X'C2' to X'C5' in it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7840C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7840C.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS A-EBC RECORD CONTAINS 5 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  W1 PIC X(5) VALUE "ABCDE".
       01  W2.
           05  W2-T PIC X.
           05  W2-B PIC 9(8) COMP.
       01  W2-X REDEFINES W2 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           WRITE FILE F FROM W1.
           CLOSE F.
           MOVE ALL "*" TO W2-X.
           OPEN INPUT F.
           READ F INTO W2 AT END DISPLAY "NO RECORD" END-READ.
           CLOSE F.
           DISPLAY "READ [" W2-X "]".
           STOP RUN.
