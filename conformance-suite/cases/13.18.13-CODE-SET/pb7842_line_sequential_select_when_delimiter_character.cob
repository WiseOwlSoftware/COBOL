      *>--- conformance-case
      *> id: pb7842_line_sequential_select_when_delimiter_character
      *> rules: [GR-13.18.13.4-4, GR-13.18.13.4-6]
      *> accept: {from: 2023}
      *> constructs: [select-when-clause-2002]
      *> requires: [A.1-184-ebcdic, A.3-27, A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 13.18.13.4 GR6 b) replaces each native character of the items of the selected entry (GR4) "with its
      *> associated coded character". In CCSID 37 that of U+008E is X'0A', the line delimiter of the file, so the record cannot be
      *> one line sequential record (9.1.7.2): the character is outside the file's line sequential character set (A.1 item 115) and
      *> the WRITE is unsuccessful with the I-O status '71' (14.9.51.4 GR23). That of U+0085 is X'15', no line delimiter: the
      *> WRITE is successful, and the READ delivers the character again (ORD 134) in the file's only record.
      *> Why it can fail: the delimiter's byte written inside the record, or every control of the medium refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7842C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "PB7842C.dat"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS SS.
       DATA DIVISION.
       FILE SECTION.
       FD  S CODE-SET IS A-EBC.
       01  S1 SELECT WHEN K1.
           05  S1-K PIC X.
               88  K1 VALUE "A".
           05  S1-T PIC X(4).
       01  S2 SELECT WHEN OTHER.
           05  S2-K PIC X.
           05  S2-T PIC X(2).
       WORKING-STORAGE SECTION.
       01  O PIC 999.
       01  SS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT S.
           MOVE "ABxCD" TO S1.
           MOVE FUNCTION CHAR (143) TO S1-T (2:1).
           WRITE S1.
           DISPLAY "W1 " SS.
           MOVE FUNCTION CHAR (134) TO S1-T (2:1).
           WRITE S1.
           DISPLAY "W2 " SS.
           CLOSE S.
           OPEN INPUT S.
           READ S.
           MOVE FUNCTION ORD (S1-T (2:1)) TO O.
           DISPLAY "R1 " SS " " S1-K S1-T (1:1) S1-T (3:2) " " O.
           READ S AT END DISPLAY "END" END-READ.
           CLOSE S.
           STOP RUN.
