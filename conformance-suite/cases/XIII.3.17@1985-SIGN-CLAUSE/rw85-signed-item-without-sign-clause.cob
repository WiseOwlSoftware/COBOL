      *>--- conformance-case
      *> id: rw85-signed-item-without-sign-clause
      *> rules: [1985-GR-XIII.3.17.4-2]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.17.4 GR2: a numeric entry "whose PICTURE contains
      *> the character 'S', but to which no optional SIGN clause
      *> applies, has an operational sign", whose position and
      *> representation are the implementor's. The two details print 5
      *> and -5, so their characters differ. Fails if the sign is lost.
      *> The characters themselves are not looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AB01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85AB01.TXT".
           SELECT CHK ASSIGN TO "SE85AB01.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-END  PIC X VALUE "N".
       01  WS-I    PIC 99 VALUE ZERO.
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  WS-LAST PIC X(20) VALUE LOW-VALUES.
       01  WS-SEEN PIC 9 VALUE ZERO.
       01  WS-V    PIC S9.
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "*".
           02  COLUMN 3 PIC S9 SOURCE WS-V.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE 5 TO WS-V.
           GENERATE DE-1.
           MOVE -5 TO WS-V.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           PERFORM READ-BACK.
           STOP RUN.
       TAKE-LINE.
           IF WS-LINE (1:1) = "*"
               ADD 1 TO WS-SEEN
               IF WS-SEEN = 2
                   IF WS-LINE = WS-LAST
                       DISPLAY "ONE LINE TWICE"
                   ELSE
                       DISPLAY "TWO DIFFERENT LINES"
                   END-IF
               END-IF
               MOVE WS-LINE TO WS-LAST
           END-IF.
       READ-BACK.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-END = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-END
                   NOT AT END PERFORM TAKE-CHARACTER
               END-READ
           END-PERFORM.
           CLOSE CHK.
       TAKE-CHARACTER.
           IF CHK-REC = SYM-LF
               PERFORM TAKE-LINE
               MOVE SPACES TO WS-LINE
               MOVE ZERO TO WS-I
           ELSE
               IF CHK-REC NOT = SYM-CR
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
