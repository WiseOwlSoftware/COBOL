*>--- conformance-case
*> id: suite14_lowest_algebraic_values
*> rules: [AR-15.58.3-1, AR-15.58.3-2, RV-15.58.4-2,
*>    RV-15.6-T21.52, 2014-RV-15.54.3-2, 2014-RV-15.6-T22.48,
*>    2014-AR-15.54.2-1, 2014-RV-15.54-T1.4, 2014-RV-15.54-T1.1]
*> accept: {from: 2014}
*> requires: [A.3-15, A.3-16, A.3-17]
*> source-format: free
*>---
      *> FUNCTION LOWEST-ALGEBRAIC over the descriptions of the table in
      *> §2014:15.54.3 RV2 (§2023:15.58.4 RV2). The line for BINARY-CHAR
      *> SIGNED is left out: its lowest value is the implementor's. An
      *> unsigned item has no negative value, so its lowest value is 0.
      *> The lowest finite FLOAT-BINARY-64 value is about -1.7977E+308.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LOWA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-S999    PIC S999.
       01 B-S9KBIN  PIC S9(4) USAGE BINARY.
       01 C-99V999  PIC 99V9(3).
       01 D-EDCR    PIC $**,**9.99BCR.
       01 E-EDPLAIN PIC $**,**9.99.
       01 G-BCU     USAGE BINARY-CHAR UNSIGNED.
       01 H-FB64    USAGE FLOAT-BINARY-64.
       01 SR        PIC -9(6).9(3).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LOWEST-ALGEBRAIC(A-S999)    TO SR
           DISPLAY "S999=" SR
           MOVE FUNCTION LOWEST-ALGEBRAIC(B-S9KBIN)  TO SR
           DISPLAY "S9K-BINARY=" SR
           MOVE FUNCTION LOWEST-ALGEBRAIC(C-99V999)  TO SR
           DISPLAY "U99V999=" SR
           MOVE FUNCTION LOWEST-ALGEBRAIC(D-EDCR)    TO SR
           DISPLAY "EDITED-CR=" SR
           MOVE FUNCTION LOWEST-ALGEBRAIC(E-EDPLAIN) TO SR
           DISPLAY "EDITED-PLAIN=" SR
           MOVE FUNCTION LOWEST-ALGEBRAIC(G-BCU)     TO SR
           DISPLAY "BINCHAR-UNSIGNED=" SR
           IF FUNCTION LOWEST-ALGEBRAIC(H-FB64) < -1.79E+308
               DISPLAY "FB64-NATIVE=OK"
           ELSE
               DISPLAY "FB64-NATIVE=BAD"
           END-IF
           STOP RUN.
       END PROGRAM S14LOWA.
