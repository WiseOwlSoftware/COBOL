*>--- conformance-case
*> id: pb8481_report_sum_subscript_varying
*> rules: [SR-13.18.54.3-5, GR-13.18.54.4-1, GR-13.18.54.4-7,
*>    GR-13.18.54.4-9, GR-13.18.64.4-3, GR-13.18.64.4-4,
*>    2014-SR-13.18.54.2-5, 2014-GR-13.18.54.3-1, 2014-GR-13.18.54.3-7,
*>    2014-GR-13.18.54.3-9, 2014-GR-13.18.64.3-3, 2014-GR-13.18.64.3-4,
*>    2002-SR-13.16.52.2-4, 2002-GR-13.16.52.3-1, 2002-GR-13.16.52.3-7,
*>    2002-GR-13.16.52.3-9, 2002-GR-13.16.62.3-3, 2002-GR-13.16.62.3-4]
*> accept: {from: 2002}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: it reads the report file back, and the report writer
*>   logical record structure of that file is defined by the
*>   implementor (2002 13.3.4.3 GR4).
*>
*> A SUM clause whose identifier-1 is subscripted by the VARYING counter of
*> its entry, or of an entry it is subordinate to.
*>
*> The rule for identifier-1 is that it "shall specify a numeric data item
*> not defined in the report section" (2002 13.16.52.2 SR4, 2014 13.18.54.2
*> SR5, 2023 13.18.54.3 SR5): TE (V) is an item of the working-storage
*> section. The counter may be referenced "within the current entry or a
*> subordinate entry" (2023 13.18.64.3 SR2).
*>
*> DERIVATION. Each occurrence of the entry has its own sum counter
*> (SUM GR1), its counter V is FROM for the first occurrence and BY is added
*> for each later one (VARYING GR3), and that value persists for the
*> occurrence (GR4). An identifier-1 addend is added at every GENERATE, or at
*> the GENERATE of a detail of the UPON phrase (SUM GR7c), so occurrence n
*> totals the element its V names over those GENERATE statements.
*>   The GENERATE statements, in order, with the content of TE and TN:
*>     1  D1, K = 1   TE = 1 2 3 4 5 6   TN = 1 2 3 / 4 5 6
*>     2  D2, K = 1   the same
*>     3  D1, K = 2   TE = 11 12 13 14 15 16   TN = the same
*>   CONTROL FOOTING K after 1 and 2, a line for each of
*>     A  VARYING V SUM TE (V)                  2 4 6
*>     R  the same RESET ON FINAL               2 4 6
*>   CONTROL FOOTING K after 3
*>     A  11 12 13, its counters set to zero after the first footing
*>     R  2+11 4+12 6+13 = 13 16 19
*>   CONTROL FOOTING FINAL, over the three
*>     B  FROM 2 BY 2: TE (2) (4) (6) = 2+2+12, 4+4+14, 6+6+16 = 16 22 28
*>     C  a multiple COLUMN clause, FROM 6 BY -1: TE (6) (5) (4) = 28 25 22
*>     D  lines VARYING I and columns VARYING J, TN (I, J) three times:
*>        3 6 9 and 12 15 18
*>     E  two addends and a third, TE (V) TE (7 - V) ONE, V = 1 2 3: 1+6+1,
*>        1+6+1, 11+16+1 = 44, and as much for V = 2 and 3, since the first
*>        two addends always total 7 or 27
*>     U  UPON D2, only the second GENERATE: 1 2 3
*>     N  inner FROM I BY I under an outer VARYING I of 1 and 2, TE (J):
*>        J = 1 2, then 2 4: TE (1) (2) (2) (4) = 1+1+11 2+2+12 = 13 16,
*>        and 16 22
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8481A.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB8481A.TXT".
    SELECT CHK ASSIGN TO "PB8481A.TXT".
DATA DIVISION.
FILE SECTION.
FD PRT REPORT IS R.
FD CHK.
01 CHK-REC PIC X.
WORKING-STORAGE SECTION.
01 K PIC 9.
01 ONE PIC 9 VALUE 1.
01 TV VALUE "010203040506".
   05 TE PIC 99 OCCURS 6.
01 NV VALUE "123456".
   05 NR OCCURS 2.
      10 TN PIC 9 OCCURS 3.
01 WS-EOF PIC X VALUE "N".
01 WS-I PIC 99 VALUE 0.
01 WS-LINE PIC X(30) VALUE SPACES.
REPORT SECTION.
RD R CONTROLS ARE FINAL K.
01 D1 TYPE DE.
   05 LINE PLUS 1 COLUMN 1 PIC X(2) VALUE "D1".
01 D2 TYPE DE.
   05 LINE PLUS 1 COLUMN 1 PIC X(2) VALUE "D2".
01 TYPE CF K.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "A".
      10 COLUMN 3 PIC 99 OCCURS 3 STEP 3 VARYING V SUM TE (V).
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "R".
      10 COLUMN 3 PIC 99 OCCURS 3 STEP 3 VARYING V SUM TE (V) RESET ON FINAL.
01 TYPE CF FINAL.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "B".
      10 COLUMN 3 PIC 99 OCCURS 3 STEP 3 VARYING V FROM 2 BY 2 SUM TE (V).
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "C".
      10 COLUMNS ARE 3 6 9 PIC 99 VARYING V FROM 6 BY -1 SUM TE (V).
   05 LINE PLUS 1 OCCURS 2 VARYING I.
      10 COLUMN 1 PIC X VALUE "D".
      10 COLUMN 3 PIC 99 OCCURS 3 STEP 3 VARYING J SUM TN (I, J).
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "E".
      10 COLUMN 3 PIC 99 OCCURS 3 STEP 3 VARYING V SUM TE (V) TE (7 - V) ONE.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "U".
      10 COLUMN 3 PIC 99 OCCURS 3 STEP 3 VARYING V SUM TE (V) UPON D2.
   05 LINE PLUS 1 OCCURS 2 VARYING I.
      10 COLUMN 1 PIC X VALUE "N".
      10 COLUMN 3 PIC 99 OCCURS 2 STEP 3 VARYING J FROM I BY I SUM TE (J).
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE 1 TO K
    OPEN OUTPUT PRT
    INITIATE R
    GENERATE D1
    GENERATE D2
    MOVE 2 TO K
    MOVE "111213141516" TO TV
    GENERATE D1
    TERMINATE R
    CLOSE PRT
    OPEN INPUT CHK
    PERFORM UNTIL WS-EOF = "Y"
       READ CHK
          AT END MOVE "Y" TO WS-EOF
          NOT AT END PERFORM TAKE-BYTE
       END-READ
    END-PERFORM
    CLOSE CHK
    PERFORM SHOW-LINE
    STOP RUN.
TAKE-BYTE.
    IF CHK-REC = X"0A" OR X"0C"
       PERFORM SHOW-LINE
    ELSE
       IF CHK-REC NOT = X"0D"
          ADD 1 TO WS-I
          MOVE CHK-REC TO WS-LINE (WS-I:1)
       END-IF
    END-IF.
SHOW-LINE.
    IF WS-LINE NOT = SPACES
       DISPLAY WS-LINE (1:10) "."
    END-IF
    MOVE SPACES TO WS-LINE
    MOVE 0 TO WS-I.
