*>--- conformance-case
*> id: pb8481_report_unprintable_varying_from
*> rules: [GR-13.18.54.4-6, GR-13.18.54.4-7, GR-13.18.54.4-8,
*>    GR-13.18.64.4-3, GR-13.18.53.4-3, 2014-GR-13.18.54.3-6, 2014-GR-13.18.54.3-8,
*>    2014-GR-13.18.64.3-3, 2002-GR-13.16.52.3-6, 2002-GR-13.16.52.3-8,
*>    2002-GR-13.16.62.3-3]
*> accept: {from: 2002}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: it reads the report file back, and the report writer
*>   logical record structure of that file is defined by the
*>   implementor (2002 13.3.4.3 GR4).
*>
*> Entries with no COLUMN clause, whose VARYING clause has FROM and BY, added
*> into a total. Such an entry prints nothing, and a SUM clause that names it
*> adds "that of the operand of the SOURCE" clause, or for an entry with a
*> SUM clause "that of the corresponding sum counter" (2023 13.18.54.4 GR6).
*>
*> DERIVATION. TE is 1 2 3 4 5 6 and there are two GENERATE statements. The
*> counter V is 3 for the first occurrence and 5 for the second (2023
*> 13.18.64.4 GR3).
*>   US: the operand is TE (V), so US holds 3 and 5 at each detail.
*>     S: an entry of as many levels of repetition, so each occurrence is
*>        added to the corresponding one (GR8a): 6 10.
*>     T: one level fewer, so all are added (GR8b): 16.
*>   UC: an unprintable sum counter for each occurrence, TE (V) with V 6
*>       then 4 added at each GENERATE: 12 8.
*>     C: in the same report group, with one level fewer, so both counters
*>        are added before its lines are printed (GR7b, GR8b): 20.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8481B.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB8481B.TXT".
    SELECT CHK ASSIGN TO "PB8481B.TXT".
DATA DIVISION.
FILE SECTION.
FD PRT REPORT IS R.
FD CHK.
01 CHK-REC PIC X.
WORKING-STORAGE SECTION.
01 K PIC 9 VALUE 1.
01 TV VALUE "123456".
   05 TE PIC 9 OCCURS 6.
01 WS-EOF PIC X VALUE "N".
01 WS-I PIC 99 VALUE 0.
01 WS-LINE PIC X(30) VALUE SPACES.
REPORT SECTION.
RD R CONTROL IS K.
01 DET TYPE DE.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "D".
      10 US PIC 9 OCCURS 2 VARYING V FROM 3 BY 2 SOURCE TE (V).
01 TYPE CF K.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "S".
      10 COLUMN 3 PIC 99 OCCURS 2 STEP 3 SUM US.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "T".
      10 COLUMN 3 PIC 99 SUM US.
   05 LINE PLUS 1.
      10 UC PIC 99 OCCURS 2 VARYING V FROM 6 BY -2 SUM TE (V).
      10 COLUMN 1 PIC X VALUE "C".
      10 COLUMN 3 PIC 99 SUM UC.
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT PRT
    INITIATE R
    GENERATE DET
    GENERATE DET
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
