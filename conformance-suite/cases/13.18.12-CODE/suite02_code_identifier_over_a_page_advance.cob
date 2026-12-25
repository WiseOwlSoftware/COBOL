      *>--- conformance-case
      *> id: suite02_code_identifier_over_a_page_advance
      *> rules: [GR-13.18.12.4-3, 2014-GR-13.18.12.3-3,
      *>    2002-GR-13.16.12.3-3, 2014-GR-13.18.12.3-1, GR-13.18.12.4-1,
      *>    2002-GR-13.16.12.3-2, 2014-GR-13.18.12.3-2, GR-13.18.12.4-2,
      *>    2002-GR-13.16.12.3-1]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.12.4 GR3 (§2014:13.18.12.3 GR3,
      *> §2002:13.16.12.3 GR3): identifier-1 "is evaluated at the
      *> start of the processing for each body group, either during
      *> page advance processing, as detailed in the GENERATE
      *> statement, or whenever page advance processing is not
      *> performed. The resultant value is used until the next
      *> evaluation."
      *> A page holds a heading, two details and a footing. The
      *> code is A for the first detail and its page heading, and B
      *> for the second detail. The third detail does not fit: the
      *> page footing still has B, although the item holds C, and
      *> the heading and the detail of the next page have C.
      *> TERMINATE processes no body group, so the last footing has
      *> C, although the item holds D. A compiler that takes the
      *> value of the item for each line prints CPF and DPF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02CID.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S02CIDR".
           SELECT CHK ASSIGN TO "S02CIDR".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-END PIC X.
       01  W-L PIC 99.
       01  W-I PIC 99.
       01  W-LINES.
           05  W-LINE PIC X(40) OCCURS 9.
       01  W-CD PIC X.
       01  W-N PIC 9.
       REPORT SECTION.
       RD  R1 CODE IS W-CD
           PAGE LIMIT IS 4 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 3 FOOTING 3.
       01  PH1 TYPE PAGE HEADING LINE 1.
           03  COLUMN 1 PIC X(2) VALUE "PH".
       01  D1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
           03  COLUMN 2 PIC 9 SOURCE W-N.
       01  PF1 TYPE PAGE FOOTING LINE 4.
           03  COLUMN 1 PIC X(2) VALUE "PF".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           MOVE "A" TO W-CD
           MOVE 1 TO W-N
           GENERATE D1
           MOVE "B" TO W-CD
           MOVE 2 TO W-N
           GENERATE D1
           MOVE "C" TO W-CD
           MOVE 3 TO W-N
           GENERATE D1
           MOVE "D" TO W-CD
           TERMINATE R1
           CLOSE PRT
           MOVE "N" TO W-END
           MOVE 1 TO W-L
           MOVE 0 TO W-I
           MOVE SPACES TO W-LINES
           OPEN INPUT CHK
           PERFORM UNTIL W-END = "Y"
               READ CHK
                   AT END MOVE "Y" TO W-END
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM
           CLOSE CHK
           PERFORM VARYING W-L FROM 1 BY 1 UNTIL W-L > 9
               IF W-LINE (W-L) NOT = SPACES
                   DISPLAY "[" W-LINE (W-L) (1:4) "]"
               END-IF
           END-PERFORM
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = X"0A" OR CHK-REC = X"0C"
               IF W-I > 0
                   ADD 1 TO W-L
                   MOVE 0 TO W-I
               END-IF
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO W-I
                   MOVE CHK-REC TO W-LINE (W-L) (W-I:1)
               END-IF
           END-IF.
