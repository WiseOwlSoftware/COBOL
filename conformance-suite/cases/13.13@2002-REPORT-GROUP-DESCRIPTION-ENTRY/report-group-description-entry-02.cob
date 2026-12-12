      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-rg-implied-picture
      *> rules: [2002-SR-13.13.2-14]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.13.2 SR14 - "The PICTURE clause may be omitted for an
      *> elementary item when an alphanumeric, boolean or national
      *> literal is specified in the VALUE clause." The implied picture
      *> is X(length), 1(length) or N(length), length the literal's
      *> length. The granted form: four report items with COLUMN and
      *> VALUE and no PICTURE, one of each literal class, are accepted.
      *> §2002:13.16.14.3 GR3: the printable-size is "the number of
      *> columns required for printing the characters described by the
      *> item's PICTURE clause"; GR8: "The position of the item's
      *> leftmost character is obtained by adding integer-2 to the
      *> current line's horizontal counter", and GR9 makes each item's
      *> rightmost column the new counter. So COLUMN PLUS 1 places an
      *> item in the column right after the item before it, and each
      *> implied length shows as where every later item starts.
      *> Every cite.py --check here is OK.
      *> DERIVATION (one detail line; counter after each item):
      *>   "ABC"   -> PIC X(3)  columns 1-3     counter 3
      *>   "DEFGH" -> PIC X(5)  columns 4-8     counter 8
      *>   B"101"  -> PIC 1(3)  columns 9-11    counter 11
      *>   N"XY"   -> PIC N(2)  columns 12-13   counter 13 (one
      *>              column per national character: the width is
      *>              the implementor's, §2002:13.16.14.3 GR2,
      *>              implementor choice DOC-A.1-160)
      *>   "Z" (PIC X written) at COLUMN PLUS 1 -> column 14
      *>   printed line "ABCDEFGH101XYZ", shown in a 20-column frame
      *>   (the frame is spaces past column 14 however the line is
      *>   padded): "[ABCDEFGH101XYZ      ]".
      *> A leg fails if an entry without PICTURE is refused, if any
      *> implied length differs from the literal's (every later item
      *> shifts), or if the boolean or national value is not printed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RGD05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2rgd01.txt".
           SELECT CHK ASSIGN TO "g2rgd01.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 VALUE "ABC".
               05  COLUMN PLUS 1 VALUE "DEFGH".
               05  COLUMN PLUS 1 VALUE B"101".
               05  COLUMN PLUS 1 VALUE N"XY".
               05  COLUMN PLUS 1 PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D" AND CHK-REC NOT = X"0C"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE(1:20) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM G2RGD05.
      *>--- test
      *> id: g2-rgd-next-group-level-1
      *> rules: [2002-SR-13.13.2-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.13.2 SR6 - "The NEXT GROUP clause may be specified
      *>  only in a level 1 entry." The granted form: NEXT GROUP written
      *>  in level 1 entries, once in a level 01 group entry whose LINE
      *>  is on a subordinate level 05 entry (D1), once in a level 01
      *>  that carries its own LINE (D2); both are accepted and act.
      *> "The NEXT GROUP clause modifies the value of the current
      *>  report's LINE-COUNTER after the printing of the last line"
      *>  (§2002:13.16.35.3 GR2), so LINE-COUNTER after each GENERATE
      *>  is the observable.
      *> DERIVATION:
      *>  GENERATE D1: first body group since INITIATE, no page fit
      *>   test (§2002:13.16.33.3 GR4); absolute LINE 3 -> line 3
      *>   (§2002:13.16.33.3 GR5a. NEXT GROUP PLUS 2 is relative and
      *>   3 + 2 is less than FOOTING 18, so "integer-2 is added to
      *>   LINE-COUNTER" (§2002:13.16.35.3 GR4b -> "LC 05" (03 without
      *>   the clause).
      *>  GENERATE D2: relative LINE PLUS 1, trial sum 5 + 1 = 6 is not
      *>   above LAST DETAIL 15, page fit successful (§2002:13.16.33.3
      *>   GR4); not the first body group on the page, so line
      *>   5 + 1 = 6 (GR5 b 3.). NEXT GROUP 9 is absolute and 6 is less
      *>   than 9, so "LINE-COUNTER is set equal to integer-1"
      *>   (§2002:13.16.35.3 GR4a -> "LC 09".
      *>  GENERATE D3 (no NEXT GROUP): trial sum 9 + 1 = 10, line 10
      *>   -> "LC 10" (07 without D2's NEXT GROUP).
      *> Fails if NEXT GROUP is refused in a level 1 entry, or if it
      *> does not move LINE-COUNTER as GR4 a and b require.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RGD02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2rgd02.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       REPORT SECTION.
       RD  R PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 18.
       01  D1 TYPE DETAIL NEXT GROUP PLUS 2.
           05  LINE 3.
               10  COLUMN 1 PIC XX VALUE "D1".
       01  D2 TYPE DETAIL LINE PLUS 1 NEXT GROUP 9.
           05  COLUMN 1 PIC XX VALUE "D2".
       01  D3 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC XX VALUE "D3".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE D1.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LC " WS-LC.
           GENERATE D2.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LC " WS-LC.
           GENERATE D3.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LC " WS-LC.
           TERMINATE R.
           CLOSE PRT.
           GOBACK.
       END PROGRAM G2RGD02.
      *>--- test
      *> id: g2-rgd-send-from-report-item
      *> rules: [2002-SR-13.13.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.13.2 SR7 - "The data-name shall not be referenced in
      *>  any other way." PV, a report data-name, is named as
      *>  identifier-1 of SEND cd-name-1 FROM identifier-1, a
      *>  communication statement (a 2002-only reach, the facility
      *>  obsolete at 2002): none of the permitted references (GENERATE,
      *>  USE BEFORE REPORTING, SUM counter qualifier, UPON, SUM
      *>  operand). Expected: refused at line 42. The same program with
      *>  SEND OUT-CD FROM W is accepted at 2002; the permitted
      *>  references are witnessed by g2-rgd-elementary-clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RGD04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "g2rgd04.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "ABC".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-ST
           SYMBOLIC DESTINATION IS OUT-DEST.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC X(3) SOURCE W.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           SEND OUT-CD FROM PV WITH EMI.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
