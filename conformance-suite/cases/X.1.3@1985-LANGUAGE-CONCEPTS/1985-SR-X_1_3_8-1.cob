      *>--- conformance-case
      *> id: 1985-SR-X_1_3_8-1
      *> rules: [1985-SR-X.1.3.8-1, 1985-SR-X.1.3.8-p2]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-X_1_3_8-1-control
      *>---
      *> §1985:X.1.3.8 p2: "may be referenced only by statements and
      *> entries in that program in which the user-defined word is
      *> declared"
      *> The contained program names the cd-name CDOUT of the program
      *> that contains it; the paragraph is never executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15CNO.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05  CFLAG PIC X.
               88  CFLAG-ON VALUE "Y".
           05  FILLER PIC X(22).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "Y" TO CFLAG.
           CALL "S15CNI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15CNI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(5) VALUE "INNER".
           88  W-ON VALUE "INNER".
       COMMUNICATION SECTION.
       CD  CDOWN FOR OUTPUT
           DESTINATION COUNT IS DC2
           TEXT LENGTH IS TL2
           STATUS KEY IS SK2
           ERROR KEY IS EK2
           SYMBOLIC DESTINATION IS SD2.
       PROCEDURE DIVISION.
       IN-P.
           MOVE "INNER" TO W.
           DISPLAY W.
           EXIT PROGRAM.
       NEVER-P.
<<         SEND CDOUT FROM W WITH EMI.
       END PROGRAM S15CNI.
       END PROGRAM S15CNO.
