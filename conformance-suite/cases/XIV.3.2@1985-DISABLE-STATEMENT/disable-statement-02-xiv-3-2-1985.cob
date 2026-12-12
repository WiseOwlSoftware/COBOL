      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIV_3_2_4-1-repeated-destination
      *> rules: [1985-GR-XIV.3.2.4-1, 1985-GR-XIV.3.3.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.2.4 GR1: "No action is taken when a DISABLE statement
      *> is executed which specifies a source or destination which is
      *> already disconnected, except that the value in the status key
      *> data item indicates this condition". Which destinations were so
      *> is judged when the statement begins: D3, connected, named in two
      *> occurrences of the DESTINATION TABLE is disconnected by DISABLE
      *> (status 00, error keys 0 0), not reported "already disconnected"
      *> by its second occurrence. A second DISABLE finds it so (15, 5 5).
      *> D3, D9 (unknown), D3 gives 20 and the error keys 0 1 0 (Tables 1
      *> and 2, §1985:XIV.2.2.5 and §1985:XIV.2.2.6). The same of ENABLE
      *> OUTPUT (§1985:XIV.3.3.4 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR3241DUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION TABLE OCCURS 3 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""destinations"":[{""name"":""D3""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE 2 TO OUT-CNT.
           MOVE "D3" TO OUT-DEST (1) OUT-DEST (2).
           DISABLE OUTPUT COUT.
           DISPLAY "DIS D3 D3     " OUT-STAT " "
               OUT-ERR (1) OUT-ERR (2).
           DISABLE OUTPUT COUT.
           DISPLAY "DIS D3 D3 AGN " OUT-STAT " "
               OUT-ERR (1) OUT-ERR (2).
           ENABLE OUTPUT COUT.
           DISPLAY "ENA D3 D3     " OUT-STAT " "
               OUT-ERR (1) OUT-ERR (2).
           MOVE 3 TO OUT-CNT.
           MOVE "D9" TO OUT-DEST (2).
           MOVE "D3" TO OUT-DEST (3).
           DISABLE OUTPUT COUT.
           DISPLAY "DIS D3 D9 D3  " OUT-STAT " " OUT-ERR (1)
               OUT-ERR (2) OUT-ERR (3).
           ENABLE OUTPUT COUT.
           DISPLAY "ENA D3 D9 D3  " OUT-STAT " " OUT-ERR (1)
               OUT-ERR (2) OUT-ERR (3).
           EXIT PROGRAM.
       END PROGRAM GR3241DUP.
      *>--- test
      *> id: 1985-GR-XIV_3_2_4-2
      *> rules: [1985-GR-XIV.3.2.4-2]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.2.4 GR2 (THE DISABLE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISTEST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD OUTCD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO OUT-COUNT.
           MOVE "TERM1" TO OUT-DEST.
           MOVE 5 TO OUT-LEN.
           SEND OUTCD FROM MSG WITH EMI.
           DISABLE OUTPUT OUTCD WITH KEY "PASSWORD".
           DISPLAY "DISABLED".
           EXIT PROGRAM.
       END PROGRAM DISTEST.
