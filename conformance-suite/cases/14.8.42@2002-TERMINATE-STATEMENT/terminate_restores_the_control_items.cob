*>--- conformance-case
*> id: terminate_restores_the_control_items
*> rules: [2002-GR-14.8.42.3-3, 2014-GR-14.9.42.3-3, GR-14.9.46.4-3]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:14.9.46.4 GR3 (§2014:14.9.42.3 GR3, §2002:14.8.42.3 GR3): TERMINATE
*> changes the control data items to their prior values (a), prints each
*> control footing from the minor one on (b) and the report footing (c), and
*> restores the control data items to the values they had at its start (d).
*> The GENERATE saw A1; the program then moves B2 to the two items. So the
*> procedures of the footings see A1, and the items hold B2 again after
*> TERMINATE. A compiler that does not change the items shows B2 in the
*> footings; one that does not restore them shows AFTER A1; one that prints
*> from the major footing on changes the order of the lines.
IDENTIFICATION DIVISION.
PROGRAM-ID. TERMRES.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT ASSIGN TO "termres.rpt".
DATA DIVISION.
FILE SECTION.
FD RPT REPORT IS R-1.
WORKING-STORAGE SECTION.
01 MAJ PIC X VALUE "A".
01 MNR PIC X VALUE "1".
REPORT SECTION.
RD R-1 CONTROLS ARE FINAL MAJ MNR.
01 DET-1 TYPE DE LINE PLUS 1.
   02 COLUMN 1 PIC X VALUE "D".
01 CF-MAJ TYPE CF MAJ LINE PLUS 1.
   02 COLUMN 1 PIC X SOURCE IS MAJ.
01 CF-MNR TYPE CF MNR LINE PLUS 1.
   02 COLUMN 1 PIC X SOURCE IS MNR.
01 CF-FIN TYPE CF FINAL LINE PLUS 1.
   02 COLUMN 1 PIC X VALUE "F".
01 RF-1 TYPE RF LINE PLUS 1.
   02 COLUMN 1 PIC X VALUE "R".
PROCEDURE DIVISION.
DECLARATIVES.
D-MNR SECTION.
    USE BEFORE REPORTING CF-MNR.
D-MNR-P.
    DISPLAY "MINOR FOOTING " MAJ MNR.
D-MAJ SECTION.
    USE BEFORE REPORTING CF-MAJ.
D-MAJ-P.
    DISPLAY "MAJOR FOOTING " MAJ MNR.
D-FIN SECTION.
    USE BEFORE REPORTING CF-FIN.
D-FIN-P.
    DISPLAY "FINAL FOOTING " MAJ MNR.
D-RF SECTION.
    USE BEFORE REPORTING RF-1.
D-RF-P.
    DISPLAY "REPORT FOOTING".
END DECLARATIVES.
MAIN SECTION.
M-1.
    OPEN OUTPUT RPT
    INITIATE R-1
    GENERATE DET-1
    MOVE "B" TO MAJ
    MOVE "2" TO MNR
    DISPLAY "TERMINATE " MAJ MNR
    TERMINATE R-1
    DISPLAY "AFTER " MAJ MNR
    CLOSE RPT
    STOP RUN.
