      *>--- conformance-case
      *> id: suite14_write_past_record_size
      *> rules: [GR-14.9.51.4-13, 2014-GR-14.9.47.3-13]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> When more bytes are written than record-name-1 has, the content
      *> of the bytes past its end is undefined (§2023:14.9.51.4 GR13,
      *> §2014:14.9.47.3 GR13), so only the five bytes of the record are
      *> shown.
      *> The number of bytes written comes from the RECORD clause: 12 and
      *> 9 from the DEPENDING ON item (§2023:13.18.43.4 GR13 a).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14WPST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VF ASSIGN TO "s14wpst-v.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS VF-ST.
           SELECT FF ASSIGN TO "s14wpst-f.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FF-ST.
           SELECT GF ASSIGN TO "s14wpst-g.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS GF-ST.
           SELECT IF1 ASSIGN TO "s14wpst-i.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS IF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  VF
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON VF-LEN.
       01  VF-SHORT          PIC X(5).
       01  VF-LONG           PIC X(20).
       FD  FF
           RECORD CONTAINS 20 CHARACTERS.
       01  FF-SHORT          PIC X(5).
       01  FF-LONG           PIC X(20).
       FD  GF
           RECORD CONTAINS 20 CHARACTERS.
       01  GF-ONLY           PIC X(5).
       FD  IF1.
       01  IF-SHORT          PIC X(5).
       01  IF-LONG           PIC X(20).
       WORKING-STORAGE SECTION.
       01  VF-ST             PIC XX.
       01  FF-ST             PIC XX.
       01  GF-ST             PIC XX.
       01  IF-ST             PIC XX.
       01  VF-LEN            PIC 99.
       01  WS-SRC            PIC X(20) VALUE "0123456789ABCDEFGHIJ".
       01  WS-GF             PIC X(20).
       01  VF-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           OPEN OUTPUT VF FF GF IF1.
           MOVE ALL "Z" TO VF-LONG
           MOVE "ABCDE" TO VF-SHORT
           MOVE 12 TO VF-LEN
           WRITE VF-SHORT
           MOVE VF-LEN TO VF-LEN-E
           DISPLAY "V1 WRITE=" VF-ST " VF-LEN=" VF-LEN-E
           MOVE ALL "Y" TO VF-LONG
           MOVE 9 TO VF-LEN
           WRITE VF-SHORT FROM WS-SRC
           MOVE VF-LEN TO VF-LEN-E
           DISPLAY "V2 WRITE=" VF-ST " VF-LEN=" VF-LEN-E
           MOVE ALL "Z" TO FF-LONG
           MOVE "ABCDE" TO FF-SHORT
           WRITE FF-SHORT
           DISPLAY "F1 WRITE=" FF-ST
           MOVE ALL "Y" TO FF-LONG
           WRITE FF-SHORT FROM WS-SRC
           DISPLAY "F2 WRITE=" FF-ST
           MOVE "QRSTU" TO GF-ONLY
           WRITE GF-ONLY
           DISPLAY "G1 WRITE=" GF-ST
           MOVE ALL "Z" TO IF-LONG
           MOVE "ABCDE" TO IF-SHORT
           WRITE IF-SHORT
           DISPLAY "I1 WRITE=" IF-ST
           CLOSE VF FF GF IF1
           OPEN INPUT VF FF GF IF1
           READ VF AT END CONTINUE END-READ
           MOVE VF-LEN TO VF-LEN-E
           DISPLAY "V1 READ=" VF-ST " LEN=" VF-LEN-E
                   " [" VF-LONG (1:5) "]"
           READ VF AT END CONTINUE END-READ
           MOVE VF-LEN TO VF-LEN-E
           DISPLAY "V2 READ=" VF-ST " LEN=" VF-LEN-E
                   " [" VF-LONG (1:5) "]"
           READ FF AT END CONTINUE END-READ
           DISPLAY "F1 READ=" FF-ST " [" FF-LONG (1:5) "]"
           READ FF AT END CONTINUE END-READ
           DISPLAY "F2 READ=" FF-ST " [" FF-LONG (1:5) "]"
           READ GF INTO WS-GF AT END CONTINUE END-READ
           DISPLAY "G1 READ=" GF-ST " [" WS-GF (1:5) "]"
           READ IF1 AT END CONTINUE END-READ
           DISPLAY "I1 READ=" IF-ST " [" IF-LONG (1:5) "]"
           CLOSE VF FF GF IF1
           STOP RUN.
