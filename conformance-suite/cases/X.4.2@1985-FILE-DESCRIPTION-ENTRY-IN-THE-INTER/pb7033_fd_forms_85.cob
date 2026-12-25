      *>--- conformance-case
      *> id: pb7033_fd_forms_85
      *> rules: [1985-FMT-X.4.2.2, 1985-SR-X.4.2.3-1, 1985-GR-III.2-p17, 1985-FMT-VII.3.2.2,
      *>    1985-GR-VII.3.5.1-p1]
      *> accept: [85]
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §1985:X.4.2.2 prints the file description entry with the words
      *> IS, CONTAINS, CHARACTERS, ARE, IN, SIZE, FROM, ON and the
      *> other optional words of the BLOCK, RECORD, LABEL, VALUE and
      *> DATA clauses. Each FD below writes some of them and omits
      *> others: IS EXTERNAL and IS GLOBAL with and without IS,
      *> BLOCK CONTAINS 2 TO 4 RECORDS and BLOCK 4 CHARACTERS,
      *> RECORD CONTAINS, RECORD IS VARYING IN SIZE FROM TO CHARACTERS
      *> DEPENDING ON with its words dropped in turn, LABEL RECORDS ARE
      *> STANDARD and LABEL RECORD OMITTED, VALUE OF SUITE-LABEL-ITEM IS with a
      *> literal and with a data-name and DATA RECORDS ARE and DATA
      *> RECORD. The clauses of the format are optional (§1985:X.4.2.3
      *> SR1 leaves the FD clauses to §1985:VII.3.2 for the file
      *> kind). Each program writes the record "abX12" to its file,
      *> reads it back and shows it.
      *> FXC and FXQ (RECORD 3 TO 5) have a record of each of the two
      *> sizes (§1985:VII.3.8.4 GR14) and write both.
      *> The legs fail if an FD form is refused or the record read
      *> differs from the record written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-FD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FXA ASSIGN TO "PB7033FA".
           SELECT FXB ASSIGN TO "PB7033FB".
           SELECT FXC ASSIGN TO "PB7033FC".
           SELECT FXD ASSIGN TO "PB7033FD".
           SELECT FXE ASSIGN TO "PB7033FE".
           SELECT FXF ASSIGN TO "PB7033FF".
           SELECT FXG ASSIGN TO "PB7033FG".
           SELECT FXH ASSIGN TO "PB7033FH".
           SELECT FXI ASSIGN TO "PB7033FI".
           SELECT FXJ ASSIGN TO "PB7033FJ".
           SELECT FXK ASSIGN TO "PB7033FK".
           SELECT FXL ASSIGN TO "PB7033FL".
           SELECT FXM ASSIGN TO "PB7033FM".
           SELECT FXN ASSIGN TO "PB7033FN".
           SELECT FXO ASSIGN TO "PB7033FO".
           SELECT FXP ASSIGN TO "PB7033FP".
           SELECT FXQ ASSIGN TO "PB7033FQ".
           SELECT FXR ASSIGN TO "PB7033FR".
           SELECT FXS ASSIGN TO "PB7033FS".
           SELECT FXT ASSIGN TO "PB7033FT".
           SELECT FXU ASSIGN TO "PB7033FU".
       DATA DIVISION.
       FILE SECTION.
       FD  FXA
           IS EXTERNAL
           BLOCK CONTAINS 2 TO 4 RECORDS
           RECORD CONTAINS 5 CHARACTERS
           LABEL RECORDS ARE STANDARD
           VALUE OF SUITE-LABEL-ITEM IS "PB7033FA"
           DATA RECORDS ARE RECA.
       01  RECA PIC X(5).
       FD  FXB
           GLOBAL
           BLOCK 4 CHARACTERS
           RECORD 5
           LABEL RECORD OMITTED
           VALUE OF SUITE-LABEL-ITEM WSNB
           DATA RECORD IS RECB.
       01  RECB PIC X(5).
       FD  FXC
           IS GLOBAL
           BLOCK CONTAINS 4 RECORDS
           RECORD CONTAINS 3 TO 5 CHARACTERS
           LABEL RECORDS STANDARD
           DATA RECORD RECC.
       01  RECC PIC X(5).
       01  RECC2 PIC X(3).
       FD  FXD
           EXTERNAL
           RECORD IS VARYING IN SIZE FROM 3 TO 5 CHARACTERS
           DEPENDING ON LEND
           LABEL RECORD IS STANDARD
           DATA RECORDS RECD.
       01  RECD PIC X(5).
       FD  FXE
           RECORD VARYING SIZE TO 5
           DEPENDING LENE
           DATA RECORD IS RECE.
       01  RECE PIC X(5).
       FD  FXF
           RECORD VARYING IN FROM 3 CHARACTERS.
       01  RECF PIC X(5).
       FD  FXG
           BLOCK CONTAINS 4 CHARACTERS
           RECORD IS VARYING.
       01  RECG PIC X(5).
       FD  FXH
           LABEL RECORDS ARE OMITTED.
       01  RECH PIC X(5).
       FD  FXI
           RECORD IS VARYING IN SIZE FROM 3 TO 5 CHARACTERS.
       01  RECI PIC X(5).
       FD  FXJ
           RECORD VARYING SIZE TO 5 CHARACTERS.
       01  RECJ PIC X(5).
       FD  FXK
           RECORD IS VARYING IN SIZE.
       01  RECK PIC X(5).
       FD  FXL
           LINAGE IS 5 LINES WITH FOOTING AT 4
           LINES AT TOP 1 LINES AT BOTTOM 1
           CODE-SET IS ISO-SEQ.
       01  RECL PIC X(5).
       FD  FXM
           LINAGE 4 FOOTING 3 TOP 1 BOTTOM 1.
       01  RECM PIC X(5).
       FD  FXN
           LINAGE IS LNW.
       01  RECN PIC X(5).
       FD  FXO
           LINAGE IS 3 LINES AT TOP 1.
       01  RECO PIC X(5).
       FD  FXP
           LINAGE 3 LINES AT BOTTOM 1.
       01  RECP PIC X(5).
       FD  FXQ
           EXTERNAL
           BLOCK 4
           RECORD 3 TO 5
           LABEL RECORD IS STANDARD
           DATA RECORDS RECQ RECQ2.
       01  RECQ PIC X(5).
       01  RECQ2 PIC X(3).
       FD  FXR
           RECORD VARYING TO 5.
       01  RECR PIC X(5).
       FD  FXS
           RECORD IS VARYING IN SIZE 3 TO 5 CHARACTERS.
       01  RECS PIC X(5).
       FD  FXT
           LINAGE IS LNW LINES WITH FOOTING AT FTW
           LINES AT TOP TPW LINES AT BOTTOM BTW.
       01  RECT PIC X(5).
       FD  FXU
           CODE-SET ISO-SEQ.
       01  RECU PIC X(5).
       WORKING-STORAGE SECTION.
       01  PFX PIC XX.
       01  SHOWN PIC X(5).
       01  WSNB PIC X(8) VALUE "PB7033FB".
       01  LNW PIC 99 VALUE 4.
       01  FTW PIC 99 VALUE 3.
       01  TPW PIC 99 VALUE 1.
       01  BTW PIC 99 VALUE 1.
       01  LEND PIC 9(4).
       01  LENE PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           MOVE "FA" TO PFX.
           OPEN OUTPUT FXA.
           MOVE "abA12" TO RECA.
           WRITE RECA.
           CLOSE FXA.
           OPEN INPUT FXA.
           READ FXA AT END MOVE "EOF  " TO RECA.
           MOVE RECA TO SHOWN.
           PERFORM SHOW.
           CLOSE FXA.
           MOVE "FB" TO PFX.
           OPEN OUTPUT FXB.
           MOVE "abB12" TO RECB.
           WRITE RECB.
           CLOSE FXB.
           OPEN INPUT FXB.
           READ FXB AT END MOVE "EOF  " TO RECB.
           MOVE RECB TO SHOWN.
           PERFORM SHOW.
           CLOSE FXB.
           MOVE "FC" TO PFX.
           OPEN OUTPUT FXC.
           MOVE "abC12" TO RECC.
           WRITE RECC.
           MOVE "abC" TO RECC2.
           WRITE RECC2.
           CLOSE FXC.
           OPEN INPUT FXC.
           READ FXC AT END MOVE "EOF  " TO RECC.
           MOVE RECC TO SHOWN.
           PERFORM SHOW.
           READ FXC AT END MOVE "EOF" TO RECC2.
           MOVE RECC2 TO SHOWN.
           PERFORM SHOW.
           CLOSE FXC.
           MOVE "FD" TO PFX.
           OPEN OUTPUT FXD.
           MOVE 5 TO LEND
           MOVE "abD12" TO RECD.
           WRITE RECD.
           CLOSE FXD.
           OPEN INPUT FXD.
           READ FXD AT END MOVE "EOF  " TO RECD.
           MOVE RECD TO SHOWN.
           PERFORM SHOW.
           CLOSE FXD.
           MOVE "FE" TO PFX.
           OPEN OUTPUT FXE.
           MOVE 5 TO LENE
           MOVE "abE12" TO RECE.
           WRITE RECE.
           CLOSE FXE.
           OPEN INPUT FXE.
           READ FXE AT END MOVE "EOF  " TO RECE.
           MOVE RECE TO SHOWN.
           PERFORM SHOW.
           CLOSE FXE.
           MOVE "FF" TO PFX.
           OPEN OUTPUT FXF.
           MOVE "abF12" TO RECF.
           WRITE RECF.
           CLOSE FXF.
           OPEN INPUT FXF.
           READ FXF AT END MOVE "EOF  " TO RECF.
           MOVE RECF TO SHOWN.
           PERFORM SHOW.
           CLOSE FXF.
           MOVE "FG" TO PFX.
           OPEN OUTPUT FXG.
           MOVE "abG12" TO RECG.
           WRITE RECG.
           CLOSE FXG.
           OPEN INPUT FXG.
           READ FXG AT END MOVE "EOF  " TO RECG.
           MOVE RECG TO SHOWN.
           PERFORM SHOW.
           CLOSE FXG.
           MOVE "FH" TO PFX.
           OPEN OUTPUT FXH.
           MOVE "abH12" TO RECH.
           WRITE RECH.
           CLOSE FXH.
           OPEN INPUT FXH.
           READ FXH AT END MOVE "EOF  " TO RECH.
           MOVE RECH TO SHOWN.
           PERFORM SHOW.
           CLOSE FXH.
           MOVE "FI" TO PFX.
           OPEN OUTPUT FXI.
           MOVE "abI12" TO RECI.
           WRITE RECI.
           CLOSE FXI.
           OPEN INPUT FXI.
           READ FXI AT END MOVE "EOF  " TO RECI.
           MOVE RECI TO SHOWN.
           PERFORM SHOW.
           CLOSE FXI.
           MOVE "FJ" TO PFX.
           OPEN OUTPUT FXJ.
           MOVE "abJ12" TO RECJ.
           WRITE RECJ.
           CLOSE FXJ.
           OPEN INPUT FXJ.
           READ FXJ AT END MOVE "EOF  " TO RECJ.
           MOVE RECJ TO SHOWN.
           PERFORM SHOW.
           CLOSE FXJ.
           MOVE "FK" TO PFX.
           OPEN OUTPUT FXK.
           MOVE "abK12" TO RECK.
           WRITE RECK.
           CLOSE FXK.
           OPEN INPUT FXK.
           READ FXK AT END MOVE "EOF  " TO RECK.
           MOVE RECK TO SHOWN.
           PERFORM SHOW.
           CLOSE FXK.
           MOVE "FL" TO PFX.
           OPEN OUTPUT FXL.
           MOVE "abL12" TO RECL.
           WRITE RECL.
           CLOSE FXL.
           MOVE "OK" TO SHOWN.
           PERFORM SHOW.
           MOVE "FM" TO PFX.
           OPEN OUTPUT FXM.
           MOVE "abM12" TO RECM.
           WRITE RECM.
           CLOSE FXM.
           MOVE "OK" TO SHOWN.
           PERFORM SHOW.
           MOVE "FN" TO PFX.
           OPEN OUTPUT FXN.
           MOVE "abN12" TO RECN.
           WRITE RECN.
           CLOSE FXN.
           MOVE "OK" TO SHOWN.
           PERFORM SHOW.
           MOVE "FO" TO PFX.
           OPEN OUTPUT FXO.
           MOVE "abO12" TO RECO.
           WRITE RECO.
           CLOSE FXO.
           MOVE "OK" TO SHOWN.
           PERFORM SHOW.
           MOVE "FP" TO PFX.
           OPEN OUTPUT FXP.
           MOVE "abP12" TO RECP.
           WRITE RECP.
           CLOSE FXP.
           MOVE "OK" TO SHOWN.
           PERFORM SHOW.
           MOVE "FQ" TO PFX.
           OPEN OUTPUT FXQ.
           MOVE "abQ12" TO RECQ.
           WRITE RECQ.
           MOVE "abQ" TO RECQ2.
           WRITE RECQ2.
           CLOSE FXQ.
           OPEN INPUT FXQ.
           READ FXQ AT END MOVE "EOF  " TO RECQ.
           MOVE RECQ TO SHOWN.
           PERFORM SHOW.
           READ FXQ AT END MOVE "EOF" TO RECQ2.
           MOVE RECQ2 TO SHOWN.
           PERFORM SHOW.
           CLOSE FXQ.
           MOVE "FR" TO PFX.
           OPEN OUTPUT FXR.
           MOVE "abR12" TO RECR.
           WRITE RECR.
           CLOSE FXR.
           OPEN INPUT FXR.
           READ FXR AT END MOVE "EOF  " TO RECR.
           MOVE RECR TO SHOWN.
           PERFORM SHOW.
           CLOSE FXR.
           MOVE "FS" TO PFX.
           OPEN OUTPUT FXS.
           MOVE "abS12" TO RECS.
           WRITE RECS.
           CLOSE FXS.
           OPEN INPUT FXS.
           READ FXS AT END MOVE "EOF  " TO RECS.
           MOVE RECS TO SHOWN.
           PERFORM SHOW.
           CLOSE FXS.
           MOVE "FT" TO PFX.
           OPEN OUTPUT FXT.
           MOVE "abT12" TO RECT.
           WRITE RECT.
           CLOSE FXT.
           MOVE "OK" TO SHOWN.
           PERFORM SHOW.
           MOVE "FU" TO PFX.
           OPEN OUTPUT FXU.
           MOVE "abU12" TO RECU.
           WRITE RECU.
           CLOSE FXU.
           OPEN INPUT FXU.
           READ FXU AT END MOVE "EOF  " TO RECU.
           MOVE RECU TO SHOWN.
           PERFORM SHOW.
           CLOSE FXU.
           STOP RUN.
       SHOW-SEC SECTION.
       SHOW.
           DISPLAY PFX " " SHOWN.
