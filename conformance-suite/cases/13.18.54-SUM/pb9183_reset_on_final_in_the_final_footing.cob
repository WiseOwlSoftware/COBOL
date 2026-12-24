*>--- conformance-case
*> id: pb9183_reset_on_final_in_the_final_footing
*> rules: [SR-13.18.54.3-8, 2014-SR-13.18.54.2-8, 2002-SR-13.16.52.2-7, GR-13.18.54.4-2,
*>    2014-GR-13.18.54.3-2, 2002-GR-13.16.52.3-2]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:13.18.54.3 SR8 (§2014:13.18.54.2 SR8, §2002:13.16.52.2 SR7): "Data-name-3 or FINAL shall be an operand of the
*> CONTROL clause" and "If the current report group is a control footing, its level of control shall be a lower level than
*> that of data-name-3". The second sentence names data-name-3 alone, so RESET ON FINAL is legal in the control footing of
*> FINAL, where the sum is reset "at the end of the processing of the control footing for the specified level of control"
*> (GR2). §1985:XIII.3.19.3 SR4 allows the footing's own level for every operand.
*> Details of 5, 6 (control A) and 7 (control B). The footings of K print the running sum and leave it alone, since they
*> reset on FINAL: 11, then 18. The footing of FINAL prints 18.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9183A.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPF ASSIGN TO "pb9183a.dat" ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD RPF REPORT IS R1.
WORKING-STORAGE SECTION.
01 K PIC X VALUE "A".
01 N PIC 99 VALUE 5.
01 SHOWN PIC Z(3)9.
REPORT SECTION.
RD R1 CONTROLS ARE FINAL K PAGE LIMIT 20 LINES.
01 D1 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
   05 COLUMN NUMBER IS 1 PIC 99 SOURCE IS N.
01 CK TYPE IS CONTROL FOOTING K LINE NUMBER IS PLUS 1.
   05 KS COLUMN NUMBER IS 1 PIC 9(4) SUM N RESET ON FINAL.
01 GF TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
   05 FS COLUMN NUMBER IS 1 PIC 9(4) SUM N RESET ON FINAL.
PROCEDURE DIVISION.
DECLARATIVES.
K-FOOT SECTION.
    USE BEFORE REPORTING CK.
K-PARA.
    MOVE KS TO SHOWN
    DISPLAY "K FOOTING " SHOWN.
FINAL-FOOT SECTION.
    USE BEFORE REPORTING GF.
F-PARA.
    MOVE FS TO SHOWN
    DISPLAY "FINAL FOOTING " SHOWN.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    OPEN OUTPUT RPF
    INITIATE R1
    GENERATE D1
    MOVE 6 TO N
    GENERATE D1
    MOVE "B" TO K
    MOVE 7 TO N
    GENERATE D1
    TERMINATE R1
    CLOSE RPF
    STOP RUN.
