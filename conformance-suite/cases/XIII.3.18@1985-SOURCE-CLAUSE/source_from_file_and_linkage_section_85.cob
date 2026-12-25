      *>--- conformance-case
      *> id: source_from_file_and_linkage_section_85
      *> rules: [1985-SR-XIII.3.18.3-1, 1985-FMT-IV.6.3.2.2.1]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.18.3 SR1: "Identifier-1 may be defined in any
      *> section of the Data Division." The report of the called
      *> program takes one column from a record of the File Section,
      *> one from the Linkage Section and one from the Working-Storage
      *> Section. The report file is read back a character at a time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCSECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ARG PIC X(2) VALUE "L1".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "SRCSECS" USING ARG.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCSECS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INF ASSIGN TO "srcsecti.dat".
           SELECT PRT ASSIGN TO "srcsect.txt".
           SELECT CHK ASSIGN TO "srcsect.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  INF.
       01  IN-REC PIC X(2).
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-ITEM PIC X(2)  VALUE "W1".
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       LINKAGE SECTION.
       01  LK-ITEM PIC X(2).
       REPORT SECTION.
       RD  R-1.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(2) SOURCE IS IN-REC.
           02  COLUMN 3 PIC X(2) SOURCE IS LK-ITEM.
           02  COLUMN 5 PIC X(2) SOURCE IS WS-ITEM.
       PROCEDURE DIVISION USING LK-ITEM.
       SUB-P.
           OPEN OUTPUT INF.
           MOVE "F1" TO IN-REC.
           WRITE IN-REC.
           MOVE "F2" TO IN-REC.
           WRITE IN-REC.
           CLOSE INF.
           OPEN INPUT INF.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           READ INF AT END DISPLAY "EARLY END".
           GENERATE DE-1.
           READ INF AT END DISPLAY "EARLY END".
           MOVE "L2" TO LK-ITEM.
           MOVE "W2" TO WS-ITEM.
           GENERATE DE-1.
           TERMINATE R-1.
           CLOSE PRT.
           CLOSE INF.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
       SUB-X.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF OR CHK-REC = SYM-FF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC = SYM-CR
                   MOVE 0 TO WS-I
               ELSE
                   ADD 1 TO WS-I
                   IF CHK-REC NOT = SPACE
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE(1:7) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM SRCSECS.
       END PROGRAM SRCSECT.
