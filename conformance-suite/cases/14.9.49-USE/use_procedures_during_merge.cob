*>--- conformance-case
*> id: use_procedures_during_merge
*> rules: [GR-14.9.49.4-7, GR-14.9.49.4-12]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:14.9.49.4 GR7a (a file-name) and GR12a (an exception-name that begins
*> with EC-I-O): "If the USE statement was invoked from a MERGE or a SORT
*> statement, the rules for those statements are followed". MERGE writes each
*> record on the GIVING file as if by a WRITE statement "such that any
*> associated USE procedures are executed" (§2023:14.9.24.4 GR13), and goes on
*> with the next record and the CLOSE.
*> The merged keys are 11, 11 and 33; of two equal ones the record of the
*> first file of USING comes first (§2023:14.9.24.4 GR4).
*>   G is indexed by the two digits. The second 11 is not greater than the key
*>   before it, status 21, and the procedure of G runs once, during the MERGE.
*>   33 is written after it, and the implicit CLOSE sets 00.
*>   H is indexed by all three digits, and the last one is an alternate key
*>   with duplicates. 331 repeats the 1 of 111: status 02, EC-I-O-WARNING, and
*>   its procedure runs once. All three records are written.
*> A compiler that ends the MERGE after a procedure loses the record 33 or
*> shows AFTER with the status of the WRITE; one that runs no procedure during
*> a MERGE shows neither the USE nor the WARNING line.
>>TURN EC-I-O-WARNING CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. USEMERGE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT B1 ASSIGN TO "usemerge-1.dat".
    SELECT B2 ASSIGN TO "usemerge-2.dat".
    SELECT G ASSIGN TO "usemerge-g.dat" ORGANIZATION IS INDEXED
        ACCESS MODE IS SEQUENTIAL RECORD KEY IS GK
        FILE STATUS IS FG.
    SELECT H ASSIGN TO "usemerge-h.dat" ORGANIZATION IS INDEXED
        ACCESS MODE IS SEQUENTIAL RECORD KEY IS HK
        ALTERNATE RECORD KEY IS HA WITH DUPLICATES
        FILE STATUS IS FH.
    SELECT SW ASSIGN TO "usemerge-w.tmp".
DATA DIVISION.
FILE SECTION.
FD B1.
01 B1-REC PIC X(3).
FD B2.
01 B2-REC PIC X(3).
FD G.
01 G-REC.
   05 GK PIC XX.
   05 GD PIC X.
FD H.
01 H-REC.
   05 HK.
      10 HN PIC XX.
      10 HA PIC X.
SD SW.
01 SR.
   05 SK PIC 99.
   05 SX PIC 9.
01 SR3.
   05 SK3 PIC 999.
WORKING-STORAGE SECTION.
01 FG PIC XX.
01 FH PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
D-G SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
D-G-P.
    DISPLAY "USE " FG.
D-W SECTION.
    USE AFTER EXCEPTION CONDITION EC-I-O-WARNING.
D-W-P.
    DISPLAY "WARNING " FH.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT B1 B2
    WRITE B1-REC FROM "111"
    WRITE B1-REC FROM "331"
    WRITE B2-REC FROM "112"
    CLOSE B1 B2
    MERGE SW ON ASCENDING KEY SK USING B1 B2 GIVING G
    DISPLAY "AFTER " FG
    OPEN INPUT G
    PERFORM 3 TIMES
        READ G NEXT AT END DISPLAY "NO MORE"
            NOT AT END DISPLAY G-REC
        END-READ
    END-PERFORM
    CLOSE G
    MERGE SW ON ASCENDING KEY SK3 USING B1 B2 GIVING H
    DISPLAY "AFTER " FH
    OPEN INPUT H
    PERFORM 3 TIMES
        READ H NEXT AT END DISPLAY "NO MORE"
            NOT AT END DISPLAY H-REC
        END-READ
    END-PERFORM
    CLOSE H
    STOP RUN.
