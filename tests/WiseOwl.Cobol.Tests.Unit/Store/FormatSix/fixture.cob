       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIXA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "indexed.dat" ORGANIZATION INDEXED
               ACCESS DYNAMIC RECORD KEY IK
               ALTERNATE RECORD KEY AK WITH DUPLICATES
               FILE STATUS FS.
           SELECT RL ASSIGN TO "relative.dat" ORGANIZATION RELATIVE
               ACCESS DYNAMIC RELATIVE KEY RK FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       FD IX RECORD IS VARYING IN SIZE FROM 12 TO 6000 CHARACTERS
           DEPENDING ON SZ.
       01 IXR.
          05 IK PIC X(6).
          05 AK PIC X(6).
          05 IT PIC X(5988).
       FD RL.
       01 RLR PIC X(40).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RK PIC 9(6).
       01 SZ PIC 9(5).
       01 N PIC 9(6).
       01 Q PIC 9(6).
       01 G PIC 9(6).
       01 M PIC 9(6).
       01 KN PIC 9(6).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT IX RL.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 400
              COMPUTE KN = FUNCTION MOD(N * 37, 401)
              MOVE KN TO IK DIVIDE KN BY 7 GIVING Q REMAINDER G
              MOVE "ALT" TO AK MOVE G(4:3) TO AK(4:3)
              MOVE ALL "x" TO IT
              COMPUTE SZ = 12 + FUNCTION MOD(KN, 50)
              IF FUNCTION MOD(KN, 40) = 0 MOVE 6000 TO SZ END-IF
              WRITE IXR
              IF FS NOT = "00" AND NOT = "02"
                 DISPLAY "W " FS END-IF
              MOVE KN TO RK M
              MOVE SPACES TO RLR
              STRING "RECORD " M DELIMITED BY SIZE INTO RLR
              WRITE RLR
              IF FS NOT = "00" DISPLAY "R " FS END-IF
           END-PERFORM.
           CLOSE IX RL.
           OPEN I-O IX RL.
           PERFORM VARYING N FROM 3 BY 3 UNTIL N > 400
              MOVE N TO KN RK MOVE KN TO IK
              DELETE IX RECORD DELETE RL RECORD
              IF FS NOT = "00" DISPLAY "D " FS END-IF
           END-PERFORM.
           CLOSE IX RL.
           DISPLAY "DONE".
           STOP RUN.
