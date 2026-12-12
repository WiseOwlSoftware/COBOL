      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1563_line_sequential_dynamic_members
      *> rules: [DOC-A.1-63, GR-12.4.5.10.3-2, GR-14.9.30.4-2, GR-14.9.30.4-15, GR-14.9.30.4-21, GR-14.9.51.4-21, GR-14.9.51.4-23, GR-14.9.51.4-3, GR-14.9.35.4-17]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB1563 - A LINE SEQUENTIAL RECORD THAT HOLDS TWO OR
      *> MORE DYNAMIC-LENGTH MEMBERS (docs/CONFORMANCE.md section 3,
      *> determination D-FRA (x)).
      *>
      *> A line is plain text.  12.4.5.10.3 GR2: "Each record in a
      *> line sequential file is terminated by an implementor-defined
      *> line delimiter."  9.1.7.2: "In line sequential files the
      *> length of each record is determined by the number of
      *> characters between the preceding line delimiter and the
      *> following line delimiter".  So every character between the
      *> delimiters is the record, and the file cannot carry the
      *> table of member lengths that a framed record carries beside
      *> it (D-FRA (v)); a second program that reads the file as
      *> PIC X(n) must see exactly the characters written.
      *>
      *> What the standard DOES require is the record AREA after a
      *> READ: 14.9.30.4 GR13 c) makes "the record" available in the
      *> record area, and 8.5.1.11.2 says a variable-length item
      *> "behaves in all respects as though it were in fact
      *> contiguous with its neighbors whenever a procedural
      *> operation is applied to a group containing it".  The group's
      *> contiguous image (DISPLAY LR, FUNCTION LENGTH(LR), 15.50.4
      *> rule 7) is therefore EXACTLY the line, padded on the right
      *> by GR15 up to the record description's minimum size (every
      *> dynamic member at zero length), truncated at its maximum.
      *> No rule says where inside that image one dynamic member ends
      *> and the next begins: that is the implementor's (the A= KY=
      *> C= columns below are D-FRA (x)'s take step, the earlier
      *> member taking the excess up to its maximum size).  Neither
      *> GnuCOBOL, IBM nor Micro Focus admits a dynamic-length item in
      *> the file section, so WiseOwl COBOL's own determination
      *> stands.
      *>
      *> Paths walked (the success paths and the first exceptions;
      *> READ '09', REWRITE '43' '49' '71', record locks and the
      *> abnormal SORT paths are the companion golden
      *> pb1563_line_sequential_dynamic_members_exceptions):
      *>   A. WRITE of three records (14.9.51.4 GR21 drops the spaces
      *>      right of the rightmost non-space character), READ of
      *>      them back, '10' at the end of the file.
      *>   B. READ '47' on a file open for output (14.9.30.4 GR2) and
      *>      WRITE '48' on one open for input (14.9.51.4 GR3), both
      *>      through the USE procedure of the file.
      *>   C. WRITE '71' of a record whose dynamic member holds a
      *>      character outside the line sequential character set
      *>      (14.9.51.4 GR23): nothing reaches the file.
      *>   D. REWRITE of a record in place (14.9.35.4 GR17), then READ
      *>      of it; and the REWRITE of a record longer than the line
      *>      it replaces, '44' (GR17 b) - the record that the READ
      *>      delivered in full is NOT a partial transfer (GR17 a),
      *>      which a variable-length group's fixed run once made it.
      *>   E. A 25-character line (a seed written byte by byte to a
      *>      record sequential file, which has no GR23) read into
      *>      the 20-character maximum: '06' and the truncated record
      *>      (GR15), the remainder by the next READ, an empty line
      *>      padded to the minimum (GR15), '10' (AT END) and '46'
      *>      (GR21) - on a file with a FILE STATUS and NO USE
      *>      procedure, which continues.
      *>   F. REWRITE after that '06' READ, which transferred only
      *>      PART of the line: '44' (14.9.35.4 GR17 a).
      *>   G. SORT ... USING / GIVING line sequential files.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1563LSDYN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF ASSIGN TO "pb1563.dat"
              ORGANIZATION IS LINE SEQUENTIAL
              FILE STATUS IS LF-ST.
           SELECT SEEDF ASSIGN TO "pb1563s.dat"
              ORGANIZATION IS SEQUENTIAL
              FILE STATUS IS SEED-ST.
           SELECT RDF ASSIGN TO "pb1563s.dat"
              ORGANIZATION IS LINE SEQUENTIAL
              FILE STATUS IS RD-ST.
           SELECT SIN ASSIGN TO "pb1563i.dat"
              ORGANIZATION IS LINE SEQUENTIAL.
           SELECT SOUT ASSIGN TO "pb1563o.dat"
              ORGANIZATION IS LINE SEQUENTIAL.
           SELECT SRTF ASSIGN TO "pb1563.srt".
       DATA DIVISION.
       FILE SECTION.
       FD LF.
       01 LR.
          05 A PIC X DYNAMIC LENGTH LIMIT 9.
          05 KY PIC X(3).
          05 C PIC X DYNAMIC LENGTH LIMIT 8.
       FD SEEDF.
       01 S-BYTE PIC X.
       FD RDF.
       01 RR.
          05 RA PIC X DYNAMIC LENGTH LIMIT 9.
          05 RKY PIC X(3).
          05 RC PIC X DYNAMIC LENGTH LIMIT 8.
       FD SIN.
       01 IR.
          05 IK PIC X(2).
          05 IA PIC X DYNAMIC LENGTH LIMIT 9.
          05 IM PIC X(3).
          05 IC PIC X DYNAMIC LENGTH LIMIT 8.
       FD SOUT.
       01 OR1.
          05 OK PIC X(2).
          05 OA PIC X DYNAMIC LENGTH LIMIT 9.
          05 OM PIC X(3).
          05 OC PIC X DYNAMIC LENGTH LIMIT 8.
       SD SRTF.
       01 SR.
          05 SK PIC X(2).
          05 SA PIC X DYNAMIC LENGTH LIMIT 9.
          05 SM PIC X(3).
          05 SC PIC X DYNAMIC LENGTH LIMIT 8.
       WORKING-STORAGE SECTION.
       01 LF-ST PIC XX.
       01 SEED-ST PIC XX.
       01 S-REC PIC X(25).
       01 S-N PIC 99.
       01 S-I PIC 99.
       01 RD-ST PIC XX.
       01 W-LEN PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       LF-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON LF.
       LF-ERR-1.
           DISPLAY "  USE LF=" LF-ST.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-1.
      *> ---- A. write three records, read them back.
           OPEN OUTPUT LF.
           MOVE "AA" TO A.
           MOVE "KEY" TO KY.
           MOVE "CCCC" TO C.
           WRITE LR.
           DISPLAY "W1=" LF-ST.
           MOVE "HI" TO A.
           MOVE "LOW" TO KY.
           MOVE "  " TO C.
           WRITE LR.
           DISPLAY "W2=" LF-ST.
           MOVE "ABCDEFGHI" TO A.
           MOVE "XYZ" TO KY.
           MOVE "12345678" TO C.
           WRITE LR.
           DISPLAY "W3=" LF-ST.
      *> ---- B1. READ while open for output: 14.9.30.4 GR2, '47'.
           READ LF AT END DISPLAY "EOF-B1".
           DISPLAY "B1=" LF-ST.
      *> ---- C. a control character in a dynamic member: '71'.
           MOVE X"01" TO A.
           WRITE LR.
           DISPLAY "C1=" LF-ST.
           CLOSE LF.
           OPEN INPUT LF.
           PERFORM 3 TIMES
              READ LF AT END DISPLAY "EOF-A"
              END-READ
              MOVE FUNCTION LENGTH(LR) TO W-LEN
              DISPLAY "R=" LF-ST " [" LR "] LEN=" W-LEN
                 " A=[" A "] KY=[" KY "] C=[" C "]"
           END-PERFORM.
           READ LF AT END DISPLAY "A4=" LF-ST.
      *> ---- B2. WRITE while open for input: 14.9.51.4 GR3, '48'.
           WRITE LR.
           DISPLAY "B2=" LF-ST.
           CLOSE LF.
      *> ---- D. REWRITE in place (same 9 characters), read again.
           OPEN I-O LF.
           READ LF AT END DISPLAY "EOF-D".
           MOVE "12" TO A.
           MOVE "789" TO KY.
           MOVE "abcd" TO C.
           REWRITE LR.
           DISPLAY "D1=" LF-ST.
      *> ---- D3. the second line is 5 characters: a 9-character
      *>         record cannot replace it, 14.9.35.4 GR17 b), '44'.
           READ LF AT END DISPLAY "EOF-D3".
           MOVE "12" TO A.
           MOVE "789" TO KY.
           MOVE "abcd" TO C.
           REWRITE LR.
           DISPLAY "D3=" LF-ST.
           CLOSE LF.
           OPEN INPUT LF.
           PERFORM 2 TIMES
              READ LF AT END DISPLAY "EOF-D2"
              END-READ
              MOVE FUNCTION LENGTH(LR) TO W-LEN
              DISPLAY "D2=" LF-ST " [" LR "] LEN=" W-LEN
                 " A=[" A "] KY=[" KY "] C=[" C "]"
           END-PERFORM.
           CLOSE LF.
      *> ---- E. a 25-character line and an empty line, no USE.
           OPEN OUTPUT SEEDF.
           MOVE "ABCDEFGHIJKLMNOPQRSTUVWXY" TO S-REC.
           PERFORM SEED-LINE.
           MOVE SPACES TO S-REC.
           PERFORM SEED-LINE.
           CLOSE SEEDF.
           OPEN INPUT RDF.
           PERFORM 3 TIMES
              READ RDF AT END DISPLAY "EOF-E"
              END-READ
              MOVE FUNCTION LENGTH(RR) TO W-LEN
              DISPLAY "E=" RD-ST " [" RR "] LEN=" W-LEN
                 " A=[" RA "] KY=[" RKY "] C=[" RC "]"
           END-PERFORM.
           READ RDF AT END DISPLAY "E4=" RD-ST.
           READ RDF AT END DISPLAY "EOF-E5".
           DISPLAY "E5=" RD-ST.
           CLOSE RDF.
      *> ---- F. REWRITE after a READ that transferred only PART of
      *>         the line: 14.9.35.4 GR17 a), '44' (the replaced
      *>         record is the whole 25-character line, so only the
      *>         truncated READ is refused - the 9-character record
      *>         of D1 above was not part of a longer line).
           OPEN I-O RDF.
           READ RDF AT END DISPLAY "EOF-F".
           DISPLAY "F1=" RD-ST " [" RR "]".
           REWRITE RR.
           DISPLAY "F2=" RD-ST.
           CLOSE RDF.
      *> ---- G. SORT ... USING / GIVING line sequential files:
      *>         the sort orders the records by the leading fixed
      *>         key; each record's contiguous image reaches the
      *>         GIVING file unchanged (the lines are exactly the
      *>         images), and READ gives it back by the take step.
           OPEN OUTPUT SIN.
           MOVE "B2" TO IK.
           MOVE "AA" TO IA.
           MOVE "KEY" TO IM.
           MOVE "CCCC" TO IC.
           WRITE IR.
           MOVE "A1" TO IK.
           MOVE "x" TO IA.
           MOVE "mid" TO IM.
           MOVE "yz" TO IC.
           WRITE IR.
           CLOSE SIN.
           SORT SRTF ON ASCENDING KEY SK USING SIN GIVING SOUT.
           OPEN INPUT SOUT.
           PERFORM 2 TIMES
              READ SOUT AT END DISPLAY "EOF-G"
              END-READ
              DISPLAY "G=[" OR1 "] K=[" OK "] A=[" OA
                 "] M=[" OM "] C=[" OC "]"
           END-PERFORM.
           CLOSE SOUT.
           GOBACK.
      *> The seed line: S-REC less its trailing spaces, then a line
      *> feed, each as a one-byte record of SEEDF (a fixed-length
      *> record sequential file, whose bytes are the records').
       SEED-LINE.
           MOVE 25 TO S-N.
           PERFORM UNTIL S-N = 0
              IF S-REC(S-N:1) NOT = SPACE EXIT PERFORM END-IF
              SUBTRACT 1 FROM S-N
           END-PERFORM.
           PERFORM VARYING S-I FROM 1 BY 1 UNTIL S-I > S-N
              MOVE S-REC(S-I:1) TO S-BYTE
              WRITE S-BYTE
           END-PERFORM.
           MOVE X"0A" TO S-BYTE.
           WRITE S-BYTE.
       END PROGRAM PB1563LSDYN.
      *>--- test
      *> id: pb706-record-sequential-below-2023
      *> rules: [FMT-12.4.5.10.2]
      *> portable: unverified
      *>---
      *> ORGANIZATION IS RECORD SEQUENTIAL is the written-out RECORD arm of
      *> the ISO 12.4.5.10.2 { LINE | RECORD } SEQUENTIAL inner choice,
      *> which arrived with line sequential organization in COBOL-2023
      *> (the Foreword names "Line Sequential file organization"; 9.1.7.2
      *> is what splits sequential files into record and line types).
      *> Before 2023 the format printed a lone SEQUENTIAL, so the word
      *> RECORD there is not a pre-2023 spelling: COBOL0900 names the
      *> edition.  The bare SEQUENTIAL spelling stays legal at every
      *> edition (kb/Work PB706).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB706NEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb706n.dat"
               ORGANIZATION IS RECORD SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb688-line-sequential-below-2023
      *> rules: [GR-12.4.5.10.3-2, FMT-12.4.5.10.2]
      *> portable: unverified
      *>---
      *> ISO 12.4.5.10.3 GR2: "The LINE SEQUENTIAL phrase specifies that the file organization is line
      *> sequential."  The phrase is a COBOL-2023 INTRODUCTION: the Foreword's list of the main changes this
      *> third edition makes over ISO/IEC 1989:2014 names "Line Sequential file organization", and 9.1.6 /
      *> 9.1.7.1 still name exactly three organizations - sequential, relative and indexed - with 9.1.7.2
      *> splitting the sequential one into its record- and line-delimited types (the { LINE | RECORD }
      *> inner choice of the 12.4.5.10.2 general format).  Below 2023 the ORGANIZATION clause therefore has
      *> only SEQUENTIAL / RELATIVE / INDEXED, and the version-conformance pass rejects the LINE phrase with
      *> COBOL0900 (registry row file-organization-line-sequential-2023).  kb/Work PB688.
      *> This is the FILE-CONTROL site - the ISO general format's own position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb688n1.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           CLOSE F
           STOP RUN.
      *>--- test
      *> id: pb327_national_line_sequential_fill
      *> rules: [GR-12.4.5.10.3-2, GR-14.9.30.4-15]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB327 - 14.9.30.4 GR15's NATIONAL SPACE FILL. "For a
      *> line sequential file, if the number of bytes in the record
      *> that is read is less than the minimum size specified by the
      *> record description entries for file-name-1, the portion of the
      *> record area that is to the right of the last valid character
      *> read is padded with trailing spaces. If the record-area
      *> associated with file-name-1 is specified implicitly or
      *> explicitly as alphanumeric, a trailing space is defined to be
      *> the alphanumeric space character. If the record-area
      *> associated with file-name-1 is specified implicitly or
      *> explicitly as national, a trailing space is defined to be the
      *> national space character."
      *> L-REC is an elementary national record area, so the fill is
      *> the NATIONAL space: U+0020 stored as the two bytes 00 20
      *> (13.18.60.4 GR8 / D-N1). ORD over the shared byte view is
      *> what distinguishes it - an alphanumeric byte pad would leave
      *> 20 20, i.e. 033/033, which is the character U+2020, not a
      *> space at all. The WRITE sheds the same national spaces, so
      *> the physical line is four bytes and the read re-fills them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB327LS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF ASSIGN TO "pb327ls.dat"
              ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD LF.
       01 L-REC PIC N(4).
       01 L-BYTES PIC X(8).
       WORKING-STORAGE SECTION.
       01 W-I PIC 99.
       01 W-O PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT LF.
           MOVE N"CD" TO L-REC.
           WRITE L-REC.
           CLOSE LF.
           OPEN INPUT LF.
           READ LF AT END DISPLAY "EOF".
           DISPLAY "L=[" L-REC "]".
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 8
               MOVE FUNCTION ORD(L-BYTES(W-I:1)) TO W-O
               DISPLAY "B" W-I "=" W-O
           END-PERFORM.
           CLOSE LF.
           GOBACK.
       END PROGRAM PB327LS.
