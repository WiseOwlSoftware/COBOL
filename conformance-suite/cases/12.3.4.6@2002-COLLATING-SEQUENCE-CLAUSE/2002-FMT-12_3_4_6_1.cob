      *>--- conformance-case
      *> id: 2002-FMT-12_3_4_6_1
      *> rules: [2002-FMT-12.3.4.6.1,
      *>    2014-FMT-12.4.4.6.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.6.1, format 1, with one alphabet-name and neither
      *> FOR ALPHANUMERIC nor FOR NATIONAL. The alphabet is STANDARD-1,
      *> which places 1 before A before B. The records are written in
      *> the order B, A, 1 and read in the sequence of the record key.
      *> A compiler that refuses this form of the clause does not
      *> compile the program. One that ignores it on a machine whose
      *> native sequence is another one (the letters before the digits,
      *> for example) displays the keys in that order. The FOR phrases,
      *> a second alphabet-name and format 2 are not in this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSEQ1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STDSEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "IDXCOLSQ"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               COLLATING SEQUENCE IS STDSEQ.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05  IKEY            PIC X.
           05  IDATA           PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-EOF              PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "B" TO IKEY
           MOVE "BBBB" TO IDATA
           WRITE IREC
           MOVE "A" TO IKEY
           MOVE "AAAA" TO IDATA
           WRITE IREC
           MOVE "1" TO IKEY
           MOVE "1111" TO IDATA
           WRITE IREC
           CLOSE IFILE
           OPEN INPUT IFILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IFILE NEXT RECORD
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY IKEY
               END-READ
           END-PERFORM
           CLOSE IFILE
           STOP RUN.
