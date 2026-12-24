      *>--- conformance-case
      *> id: pb7842_code_set_line_delimiter_character
      *> rules: [DOC-A.1-115, GR-14.9.51.4-23, GR-14.9.35.4-17]
      *> accept: {from: 2023}
      *> requires: [A.1-184-ebcdic, A.3-27, A.3-32, A.3-35, A.3-37, A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 9.1.7.2: "In line sequential files the length of each record is determined by the number of
      *> characters between the preceding line delimiter and the following line delimiter", and 13.18.13.4 GR6 b) replaces each
      *> native character "for the storage medium with its associated coded character". In CCSID 37 the line delimiter's byte
      *> X'0A' is the associated coded character of U+008E, so a record holding U+008E would be read back as two records.
      *> The character is therefore outside the line sequential character set of the file (A.1 item 115), and 14.9.51.4 GR23 and
      *> 14.9.35.4 GR17 d) make the WRITE and the REWRITE unsuccessful with the I-O status '71', the record of the file unchanged.
      *> W1  U+008E (X'0A'): 71, and the USE procedure runs. W2 the same with ADVANCING, on another file: 71.
      *> W3  U+008D (X'09', no line delimiter): 00.
      *> R1  the one record of the file is W3's (ORD 142).
      *> X1  REWRITE with U+008E: 71. R2 the record is still W3's, and the file has no other.
      *> N1 to N6  a file with no record description entry, converted by the FROM operand's description:
      *>     N1 U+008E in a display item: 71. N2 a national item is not converted, and U+010A holds the byte X'0A': 71.
      *>     N3 a national item with no such byte: 00. N4 a binary item is not converted; X'200A' holds X'0A': 71.
      *>     N5 X'208E' does not: 00. N6 the file holds the two records N3 and N5 wrote.
      *> Why it can fail: the set asked of the native characters alone, or of an unconverted item as if it were converted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7842A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7842F.dat"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS FS.
           SELECT P ASSIGN TO "PB7842P.dat"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS PS.
           SELECT N ASSIGN TO "PB7842N.dat"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS NS.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS A-EBC.
       01  F-REC PIC X(5).
       FD  P CODE-SET IS A-EBC.
       01  P-REC PIC X(5).
       FD  N CODE-SET IS A-EBC
           RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  O PIC 999.
       01  FS PIC XX.
       01  PS PIC XX.
       01  NS PIC XX.
       01  N-COUNT PIC 9 VALUE 0.
       01  W-X PIC X(3).
       01  W-N PIC N(2).
       01  W-G.
           05  W-T PIC X.
           05  W-B PIC S9(4) COMP.
       01  W-R PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       F-ERR-PARA.
           DISPLAY "USE " FS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "ABxCD" TO F-REC.
           MOVE FUNCTION CHAR (143) TO F-REC (3:1).
           WRITE F-REC.
           DISPLAY "W1 " FS.
           OPEN OUTPUT P.
           MOVE F-REC TO P-REC.
           WRITE P-REC AFTER ADVANCING 1 LINE.
           DISPLAY "W2 " PS.
           CLOSE P.
           MOVE FUNCTION CHAR (142) TO F-REC (3:1).
           WRITE F-REC.
           DISPLAY "W3 " FS.
           CLOSE F.
           OPEN I-O F.
           READ F.
           MOVE FUNCTION ORD (F-REC (3:1)) TO O.
           DISPLAY "R1 " FS " " F-REC (1:2) F-REC (4:2) " " O.
           MOVE FUNCTION CHAR (143) TO F-REC (3:1).
           REWRITE F-REC.
           DISPLAY "X1 " FS.
           CLOSE F.
           OPEN INPUT F.
           READ F.
           MOVE FUNCTION ORD (F-REC (3:1)) TO O.
           DISPLAY "R2 " FS " " F-REC (1:2) F-REC (4:2) " " O.
           READ F AT END DISPLAY "END" END-READ.
           CLOSE F.
           OPEN OUTPUT N.
           MOVE "AxB" TO W-X.
           MOVE FUNCTION CHAR (143) TO W-X (2:1).
           WRITE FILE N FROM W-X.
           DISPLAY "N1 " NS.
           MOVE NX"0041010A" TO W-N.
           WRITE FILE N FROM W-N.
           DISPLAY "N2 " NS.
           MOVE N"AB" TO W-N.
           WRITE FILE N FROM W-N.
           DISPLAY "N3 " NS.
           MOVE "A" TO W-T.
           COMPUTE W-B = 8202.
           WRITE FILE N FROM W-G.
           DISPLAY "N4 " NS.
           COMPUTE W-B = 8334.
           WRITE FILE N FROM W-G.
           DISPLAY "N5 " NS.
           CLOSE N.
           OPEN INPUT N.
           PERFORM UNTIL NS (1:1) = "1"
               READ N NEXT RECORD INTO W-R
                   AT END CONTINUE
                   NOT AT END ADD 1 TO N-COUNT
               END-READ
           END-PERFORM.
           DISPLAY "N6 " N-COUNT.
           CLOSE N.
           STOP RUN.
