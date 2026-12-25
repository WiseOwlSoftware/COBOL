      *>--- conformance-case
      *> id: e85-record-varying-depending-on-linkage-item
      *> rules: [1985-SR-VII.3.8.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.8.3 SR4: "Data-name-1 must describe an elementary
      *> unsigned integer in the Working-Storage or Linkage Section."
      *> The item of DEPENDING ON is L-LEN of the Linkage Section of the
      *> called program, whose storage is WS-LEN of the caller. The
      *> caller gives the length of each record it has written, and the
      *> program gives the length of each record it reads
      *> (§1985:VII.3.8.4): 3 and 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DLNK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 9(2).
       01  WS-OP PIC X.
       01  LEN-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE "O" TO WS-OP.
           CALL "S7DLNS" USING WS-OP WS-LEN.
           MOVE "W" TO WS-OP.
           MOVE 3 TO WS-LEN.
           CALL "S7DLNS" USING WS-OP WS-LEN.
           MOVE 5 TO WS-LEN.
           CALL "S7DLNS" USING WS-OP WS-LEN.
           MOVE "I" TO WS-OP.
           CALL "S7DLNS" USING WS-OP WS-LEN.
           MOVE "R" TO WS-OP.
           PERFORM P2 2 TIMES.
           MOVE "C" TO WS-OP.
           CALL "S7DLNS" USING WS-OP WS-LEN.
           STOP RUN.
       P2.
           MOVE 0 TO WS-LEN.
           CALL "S7DLNS" USING WS-OP WS-LEN.
           MOVE WS-LEN TO LEN-E.
           DISPLAY "LENGTH " LEN-E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DLNS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "S7DLNK.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS
               DEPENDING ON L-LEN.
       01  F-R PIC X(8).
       LINKAGE SECTION.
       01  L-OP PIC X.
       01  L-LEN PIC 9(2).
       PROCEDURE DIVISION USING L-OP L-LEN.
       S1.
           IF L-OP = "O" OPEN OUTPUT F.
           IF L-OP = "W" MOVE "ABCDEFGH" TO F-R WRITE F-R.
           IF L-OP = "I" CLOSE F OPEN INPUT F.
           IF L-OP = "R" READ F AT END DISPLAY "EARLY END".
           IF L-OP = "R" DISPLAY F-R (1:L-LEN).
           IF L-OP = "C" CLOSE F.
       S2.
           EXIT PROGRAM.
       END PROGRAM S7DLNS.
       END PROGRAM S7DLNK.
