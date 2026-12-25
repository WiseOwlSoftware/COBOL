*>--- conformance-case
*> id: pb1267_dyn_initialized_seed
*> rules: [GR-13.18.38.4-14, GR-13.18.38.4-18, DOC-A.1-61,
*>    GR-8.5.1.9.5-p1, 2014-GR-8.5.1.6.3.4-p1, 2014-SR-8.10-T1.31,
*>    2014-DOC-A.1-53, 2014-GR-13.18.38.3-18, GR-14.6.2.3.2-L2.6,
*>    2014-GR-14.6.2.1.2.1-L2.5, 2014-GR-14.9.35.3-30, GR-14.9.39.4-30,
*>    FMT-13.18.38.2, SR-8.10-T2.12]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
      *> kb/Work PB1267 - an element of a dynamic-capacity table whose OCCURS says
      *> INITIALIZED is initialized "as though they had been the subject of a statement of the form
      *> INITIALIZE ... WITH FILLER ALL TO VALUE THEN TO DEFAULT" (ISO 8.5.1.9.5; 13.18.38.4 GR18), NOT from
      *> the initial-state recipe:
      *> - a VALUE-less NUMERIC-EDITED leaf receives "Figurative constant ZEROES" (14.9.20.4 GR6 c) by MOVE,
      *>   i.e. its EDITED zero: ZZ9 -> "  0", $Z9.99 -> "$ 0.00", 999- -> "000 ", 99/99 -> "00/00";
      *> - a GROUP-level VALUE is not an INITIALIZE sender (GR5 c) 1. b names "a data-item format VALUE clause
      *>   ... in the data description entry of the elementary data item"), so RG's leaves take their own
      *>   default, spaces;
      *> - an elementary VALUE is the sender GR6 a) 3. derives from it: RV = 42.
      *> Occurrence 1 is the one the table opens with (FROM 1). "If the INITIALIZED keyword is present in the OCCURS
      *> clause, all the occurrences, if any, of the table are then initialized" (§2023:14.6.2.3.2 GRL2.6;
      *> §2014:14.6.2.1.2.1 GRL2.5), so its group VALUE "GV" is no sender either. Occurrence 2 is created by the MOVE,
      *> occurrence 3 by SET ... UP BY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1267-DYN-INITIALIZED-SEED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 R OCCURS DYNAMIC CAPACITY IN RCAP FROM 1 INITIALIZED.
             10 RX PIC X.
             10 RE1 PIC ZZ9.
             10 RE2 PIC $Z9.99.
             10 RE3 PIC 999-.
             10 RDT PIC 99/99.
             10 RG VALUE "GV".
                15 RG1 PIC X.
                15 RG2 PIC X.
             10 RV PIC 9(2) VALUE 42.
       01  RV-E1 PIC Z9.
       01  RV-E2 PIC Z9.
       01  RV-E3 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE RV (1) TO RV-E1
           DISPLAY "O1=[" RG (1) "][" RV-E1 "]".
           MOVE "A" TO RX (2).
           MOVE RV (2) TO RV-E2
           DISPLAY "C2=[" RX (2) "][" RE1 (2) "][" RE2 (2) "][" RE3 (2)
                   "][" RDT (2) "][" RG (2) "][" RV-E2 "]".
           SET RCAP UP BY 1.
           MOVE RV (3) TO RV-E3
           DISPLAY "C3=[" RX (3) "][" RE1 (3) "][" RE2 (3) "][" RE3 (3)
                   "][" RDT (3) "][" RG (3) "][" RV-E3 "]".
           STOP RUN.
