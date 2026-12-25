      *>--- conformance-case
      *> id: 1985-SR-X_1_3_8-L3_1-control
      *> rules: [1985-SR-X.1.3.8-L3.1, 1985-SR-X.1.3.8-p4]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-X_1_3_8-L3_1: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15CCOC.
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
           CALL "S15CCI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S15CCI.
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
           IF W-ON MOVE "INNER" TO W.
           DISPLAY W.
           EXIT PROGRAM.
       NEVER-P.
           DISPLAY "NEVER".
       END PROGRAM S15CCI.
       END PROGRAM S15CCOC.
