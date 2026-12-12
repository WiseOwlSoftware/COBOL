*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1294-sum-data-name-group
*> rules: [SR-13.18.54.3-4]
*> portable: unverified
*>---
*> kb/Work PB1294 - ISO 13.18.54.3 SR4: data-name-1 "shall be the name of a numeric data item in the report
*>   section". DETG is a report GROUP, not an elementary item, and carries no value of its own to add
*>   (13.18.54.4 GR6 adds a sum counter or the operand of a SOURCE or VALUE clause).
*>   cite.py: OK  13.18.54.3 4)  (Syntax rules)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1294N2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB1294N2.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-A PIC 99 VALUE 0.
REPORT SECTION.
RD  R CONTROL IS FINAL.
01  DETG TYPE DE LINE PLUS 1.
    05  DA COLUMN 1 PIC 99 SOURCE WS-A.
01  CFF TYPE CF FINAL LINE PLUS 1.
    05  TOT COLUMN 1 PIC 999 SUM DETG.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb1294-sum-data-name-group-types
*> rules: [SR-13.18.54.3-4]
*> portable: unverified
*>---
*> kb/Work PB1294 - ISO 13.18.54.3 SR4 f): "The current report group may be a detail and data-name-1 may be defined
*>   in a different detail." The SUM entry DT is in a DETAIL and names T1, an entry of a CONTROL FOOTING of the same
*>   report description: not a combination SR4 f) permits.
*>   cite.py: OK  13.18.54.3 4)  (Syntax rules)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1294N9.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB1294N9.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-A PIC 99 VALUE 0.
REPORT SECTION.
RD  R CONTROL IS FINAL.
01  DET TYPE DE LINE PLUS 1.
    05  DA COLUMN 1 PIC 99 SOURCE WS-A.
    05  DT COLUMN 5 PIC 999 SUM T1.
01  CFF TYPE CF FINAL LINE PLUS 1.
    05  T1 COLUMN 1 PIC 999 SUM DA.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb1294-sum-data-name-not-numeric
*> rules: [SR-13.18.54.3-4]
*> portable: unverified
*>---
*> kb/Work PB1294 - ISO 13.18.54.3 SR4: "Data-name-1 shall be the name of a numeric data item in the report
*>   section." The entry TXT has a PICTURE of category alphanumeric, so a SUM clause cannot name it.
*>   cite.py: OK  13.18.54.3 4)  (Syntax rules)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1294N1.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB1294N1.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-T PIC X(3) VALUE "ABC".
REPORT SECTION.
RD  R CONTROL IS FINAL.
01  DET TYPE DE LINE PLUS 1.
    05  TXT COLUMN 1 PIC X(3) SOURCE WS-T.
01  CFF TYPE CF FINAL LINE PLUS 1.
    05  TOT COLUMN 1 PIC 999 SUM TXT.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb1294-sum-data-name-repetition-maximum
*> rules: [SR-13.18.54.3-4]
*> portable: unverified
*>---
*> kb/Work PB1294 - ISO 13.18.54.3 SR4 d): "The maximum number of repetitions of data-name-1 and the subject of the
*>   entry shall be equal at each corresponding level taken in order beginning with the lowest level of nesting."
*>   CELL repeats 3 times and its total COLT repeats 4 times.
*>   cite.py: OK  13.18.54.3 4)  (Syntax rules)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1294N6.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB1294N6.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-A PIC 99 VALUE 0.
01  WS-B PIC 99 VALUE 0.
01  WS-C PIC 99 VALUE 0.
REPORT SECTION.
RD  R CONTROL IS FINAL.
01  DET TYPE DE LINE PLUS 1.
    05  CELL COLUMN 1 PIC 99 OCCURS 3 TIMES STEP 3 SOURCE WS-A WS-B WS-C.
01  CFF TYPE CF FINAL LINE PLUS 1.
    05  COLT COLUMN 1 PIC 999 OCCURS 4 TIMES STEP 4 SUM CELL.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb1294-sum-data-name-same-group-not-repeating
*> rules: [SR-13.18.54.3-4]
*> portable: unverified
*>---
*> kb/Work PB1294 - ISO 13.18.54.3 SR4 b): "If data-name-1 is specified in the same report group description as the
*>   subject of the entry, data-name-1 shall be a repeating item ... and subject to at least one more level of
*>   repetition than the subject of the entry." DA is not a repeating item, and TOT is in the same report group.
*>   cite.py: OK  13.18.54.3 4) b)  (Syntax rules)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1294N5.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB1294N5.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-A PIC 99 VALUE 0.
REPORT SECTION.
RD  R.
01  DET TYPE DE LINE PLUS 1.
    05  DA COLUMN 1 PIC 99 SOURCE WS-A.
    05  TOT COLUMN 5 PIC 999 SUM DA.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb1294-sum-data-name-subscripted
*> rules: [SR-13.18.54.3-4]
*> portable: unverified
*>---
*> kb/Work PB1294 - ISO 13.18.54.3 SR4: "If it is associated with an OCCURS clause, it shall be specified without
*>   the subscripting normally required." CELL(2) subscripts a repeating report item.
*>   cite.py: OK  13.18.54.3 4)  (Syntax rules)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1294N3.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB1294N3.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-A PIC 99 VALUE 0.
01  WS-B PIC 99 VALUE 0.
REPORT SECTION.
RD  R CONTROL IS FINAL.
01  DET TYPE DE LINE PLUS 1.
    05  CELL COLUMN 1 PIC 99 OCCURS 2 TIMES STEP 3 SOURCE WS-A WS-B.
01  CFF TYPE CF FINAL LINE PLUS 1.
    05  TOT COLUMN 1 PIC 999 SUM CELL(2).
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb1294-sum-data-name-with-upon
*> rules: [SR-13.18.54.3-4]
*> portable: unverified
*>---
*> kb/Work PB1294 - ISO 13.18.54.3 SR4 a): when data-name-1 is specified "The UPON phrase shall not be specified."
*>   cite.py: OK  13.18.54.3 4) a)  (Syntax rules)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1294N4.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB1294N4.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-A PIC 99 VALUE 0.
REPORT SECTION.
RD  R CONTROL IS FINAL.
01  DET TYPE DE LINE PLUS 1.
    05  DA COLUMN 1 PIC 99 SOURCE WS-A.
01  CFF TYPE CF FINAL LINE PLUS 1.
    05  TOT COLUMN 1 PIC 999 SUM DA UPON DET.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb5022-sum-crossfoot-same-group
*> rules: [SR-13.18.54.3-4]
*> portable: unverified
*>---
*> kb/Work PB5022 - the refused side of the COBOL-85 crossfoot (conformance:pb5022_report_sum_crossfoot_same_group is the legal side).
*>   2002:13.16.52.2 SR3 b) and 2023:13.18.54.3 SR4 b): "If data-name-1 is specified in the same report group description as the
*>   subject of the entry, data-name-1 shall be a repeating item ... and subject to at least one more level of repetition than
*>   the subject of the entry." SA and SB are not repeating items, and TOT is in the same control footing report group; the same
*>   source is legal at COBOL-85 (1985:XIII.3.19.3 SR1, XIII.3.19.4 GR9 a)).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5022N.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB5022N.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-A PIC 9 VALUE 2.
01  WS-B PIC 9 VALUE 3.
REPORT SECTION.
RD  R CONTROLS ARE FINAL.
01  DET TYPE DETAIL LINE PLUS 1.
    05  COLUMN 1 PIC 9 SOURCE WS-A.
01  CFG TYPE CONTROL FOOTING FINAL LINE PLUS 1.
    05  SA COLUMN 1 PIC 99 SUM WS-A.
    05  SB COLUMN 5 PIC 99 SUM WS-B.
    05  TOT COLUMN 9 PIC 999 SUM SA SB.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb5046-sum-not-in-control-footing
*> rules: [SR-13.18.54.3-4]
*> portable: unverified
*>---
*> kb/Work PB5046 - 1985:XIII.3.19.3 SR3: "A SUM clause can appear only in the description of a control footing report group."
*>   (cite.py: OK). TOT is a SUM entry of a detail, which COBOL-2002 and later admit (2023:13.18.54.3 SR4 f)) and COBOL-85 refuses.
*>   conformance:pb5046_report_sum_in_detail is the legal side.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5046N.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB5046N.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-A PIC 9 VALUE 2.
REPORT SECTION.
RD  R.
01  DET TYPE DE LINE PLUS 1.
    05  TOT COLUMN 5 PIC 99 SUM WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb5047-sum-addend-source-entry
*> rules: [SR-13.18.54.3-4]
*> portable: unverified
*>---
*> kb/Work PB5047 - 1985:XIII.3.19.3 SR1: "If identifier-1 is defined in the Report Section, identifier-1 must reference a sum counter."
*>   (cite.py: OK). TOT, a control footing entry, adds DA, a SOURCE entry of the detail: legal from COBOL-2002 (2023:13.18.54.4 GR6),
*>   refused at COBOL-85. conformance:pb5047_report_sum_names_source_entry is the legal side.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5047N.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB5047N.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-A PIC 9 VALUE 2.
REPORT SECTION.
RD  R CONTROLS ARE FINAL.
01  DET TYPE DE LINE PLUS 1.
    05  DA COLUMN 1 PIC 9 SOURCE WS-A.
01  CFG TYPE CONTROL FOOTING FINAL LINE PLUS 1.
    05  TOT COLUMN 1 PIC 99 SUM DA.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb1294_report_rolled_cross_report
*> rules: [SR-13.18.54.3-4, GR-13.18.54.4-7]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1294 - ISO 13.18.54.3 SR4 g) and 13.18.54.4 GR7 c) 2): a SUM clause whose data-name-1 is an entry
      *> of a DIFFERENT report description, and whose UPON phrase names a detail of one.
      *> SR4 g): "If data-name-1 specifies an entry in a different report description, there are no restrictions on
      *>   the combinations of report types of each report group."
      *>   cite.py: OK  13.18.54.3 4)  (Syntax rules)
      *> GR7 a): "If data-name-1 is the name of an entry in a different report group description, adding takes place
      *>   when the report group description containing data-name-1 is processed."
      *>   cite.py: OK  13.18.54.4 7) a)  (General rules)
      *> GR7 c) 2.: "If an UPON phrase is specified, whenever any GENERATE statement is executed for a detail
      *>   referenced by the UPON phrase."   cite.py: OK  13.18.54.4 7) c)  (General rules)
      *> 13.18.54.3 SR7: "Data-name-2 shall be the name of a detail. It may be qualified only by a report-name."
      *>   cite.py: OK  13.18.54.3 7)  (Syntax rules)
      *>
      *> DERIVATION. Two reports. RA's detail DA holds X1 (SOURCE WS-A); RB's detail DB prints WS-A and its FINAL
      *> footing CFB holds TOT, SUM X1 OF RA (a rolled total of RA's entry, added when RA processes DA - GR7 a), and UT,
      *> SUM WS-A UPON DA OF RA (added whenever a GENERATE executes for RA's detail DA - GR7 c) 2.). The program
      *> generates DA then DB for WS-A = 3 and again for WS-A = 4. DB's own GENERATEs are not events of either clause,
      *> so TOT = 3 + 4 = 7 and UT = 3 + 4 = 7 whatever DB prints. RB's file: line 1 DB(3) `003`, line 2 DB(4) `004`,
      *> line 3 the footing printed by TERMINATE RB: TOT PIC 9999 at column 1 and UT PIC 9999 at column 6 `0007 0007`.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1294XRP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTA ASSIGN TO "PB1294XRA.TXT".
           SELECT PRTB ASSIGN TO "PB1294XRB.TXT".
           SELECT CHK ASSIGN TO "PB1294XRB.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTA REPORT IS RA.
       FD  PRTB REPORT IS RB.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC 999   VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  RA.
       01  DA TYPE DE LINE PLUS 1.
           05  X1 COLUMN 1 PIC 999 SOURCE WS-A.
       RD  RB CONTROL IS FINAL.
       01  DB TYPE DE LINE PLUS 1.
           05  COLUMN 1 PIC 999 SOURCE WS-A.
       01  CFB TYPE CF FINAL LINE PLUS 1.
           05  TOT COLUMN 1 PIC 9999 SUM X1 OF RA.
           05  UT COLUMN 6 PIC 9999 SUM WS-A UPON DA OF RA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRTA.
           OPEN OUTPUT PRTB.
           INITIATE RA.
           INITIATE RB.
           MOVE 3 TO WS-A.
           GENERATE DA.
           GENERATE DB.
           MOVE 4 TO WS-A.
           GENERATE DA.
           GENERATE DB.
           TERMINATE RA.
           TERMINATE RB.
           CLOSE PRTA.
           CLOSE PRTB.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = X"0A"
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = X"0C"
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:16) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB1294XRP.
*>--- test
*> id: pb1294_report_rolled_repeating
*> rules: [SR-13.18.54.3-4, GR-13.18.54.4-7, GR-13.18.54.4-8]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1294 - ISO 13.18.54.4 GR8: a rolled total whose data-name-1 is a REPEATING item.
      *> GR8: "If the addend is data-name-1 and data-name-1 is a repeating item, repetitions of the addend are either
      *>   all added into the same sum counter or are each added into a different corresponding occurrence of the
      *>   sum counter, according to the following rules: a) If the addend and the sum counter are subject to the same
      *>   number of levels of repetition, each occurrence of the addend is added into the corresponding occurrence of
      *>   the sum counter. b) If the addend is subject to a greater number of levels of repetition than the sum
      *>   counter, ... forming the total of a complete table of occurrences of the addend ... into each occurrence of
      *>   the sum counter."
      *>   cite.py: OK  13.18.54.4 8)  (General rules)
      *> SR4 b): data-name-1 in the SAME report group description as the subject "shall be a repeating item ... and
      *>   subject to at least one more level of repetition than the subject of the entry".
      *>   cite.py: OK  13.18.54.3 4) b)  (Syntax rules)
      *> SR4 c): in a DIFFERENT report group description it "either shall not reference a repeating item or shall
      *>   reference a repeating item that is subject to at least the same number of levels of repetition as the
      *>   subject of the entry".   cite.py: OK  13.18.54.3 4) c)  (Syntax rules)
      *> SR4 d): "The maximum number of repetitions of data-name-1 and the subject of the entry shall be equal at each
      *>   corresponding level".   cite.py: OK  13.18.54.3 4)  (Syntax rules)
      *> GR7 b): "If data-name-1 is the name of an entry in the current report group description, adding takes place
      *>   during the processing of the current report group before any of the report group's lines are printed."
      *>   cite.py: OK  13.18.54.4 7) b)  (General rules)
      *> The SOURCE operand of each occurrence of CELL is the operand its repetition takes (13.18.53.4 GR4: "successive
      *>   operands are assigned to successive repeating printable items").
      *>   cite.py: OK  13.18.53.4 4)  (General rules)
      *>
      *> DERIVATION. DET has CELL, a repeating item (OCCURS 3 TIMES STEP 3) over operands WS-A WS-B WS-C, and ROWT, a
      *> SUM in the SAME group over CELL: CELL has one level of repetition and ROWT none (SR4 b: one more), so every
      *> occurrence of CELL is added into the ONE counter ROWT (GR8 b), during the processing of DET (GR7 b).
      *> CFF, a FINAL control footing (SR4 f: it may name a detail's entry), has COLT, OCCURS 3 TIMES, SUM CELL: both
      *> have one level of repetition of maximum 3 (SR4 c and d), so occurrence k of CELL is added into occurrence k of
      *> COLT (GR8 a) when DET is processed. GRAND sums ROWT, a non-repeating entry of a different group (SR4 c).
      *> Rows (WS-A, WS-B, WS-C): (1,2,3) and (10,20,30). ROWT: 6 and 60; COLT: 11 22 33; GRAND: 66.
      *> CELL is PIC 99 at columns 1, 4, 7 (STEP 3); ROWT is PIC 999 at column 12; COLT is PIC 999 at columns 1, 5, 9
      *> (STEP 4) and GRAND PIC 9999 at column 13. Line 1: `01 02 03   006`, line 2: `10 20 30   060`, line 3 (the
      *> footing at TERMINATE): `011 022 033 0066`.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1294REP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1294REP.TXT".
           SELECT CHK ASSIGN TO "PB1294REP.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC 99    VALUE 0.
       01  WS-B    PIC 99    VALUE 0.
       01  WS-C    PIC 99    VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R CONTROL IS FINAL.
       01  DET TYPE DE LINE PLUS 1.
           05  CELL COLUMN 1 PIC 99 OCCURS 3 TIMES STEP 3
               SOURCE WS-A WS-B WS-C.
           05  ROWT COLUMN 12 PIC 999 SUM CELL.
       01  CFF TYPE CF FINAL LINE PLUS 1.
           05  COLT COLUMN 1 PIC 999 OCCURS 3 TIMES STEP 4 SUM CELL.
           05  GRAND COLUMN 13 PIC 9999 SUM ROWT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           MOVE 1 TO WS-A.
           MOVE 2 TO WS-B.
           MOVE 3 TO WS-C.
           GENERATE DET.
           MOVE 10 TO WS-A.
           MOVE 20 TO WS-B.
           MOVE 30 TO WS-C.
           GENERATE DET.
           TERMINATE R.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = X"0A"
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = X"0C"
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:16) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB1294REP.
