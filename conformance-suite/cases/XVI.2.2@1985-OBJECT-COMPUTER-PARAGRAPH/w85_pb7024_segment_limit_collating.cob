      *>--- conformance-case
      *> id: w85_pb7024_segment_limit_collating
      *> rules: [1985-FMT-XVI.2.2.2, 1985-GR-XVI.2.2.4-1, 1985-GR-XVI.2.2.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024: the portable witness of the Segmentation
      *> module's OBJECT-COMPUTER paragraph. §1985:XVI.2.2.2 - the
      *> format with both PROGRAM COLLATING SEQUENCE and SEGMENT-LIMIT
      *> (segment-number 1 through 49, §1985:XVI.2.3.3 SR1).
      *> §1985:XVI.2.2.4 GR2 sends the collating sequence to the
      *> Nucleus rules: REV IS "C" "B" "A" is the program collating
      *> sequence (§1985:VI.4.4.4 GR5), so C < B < A and every other
      *> character follows them (§1985:VI.4.5.4 GR4d); the relation
      *> A > B is TRUE and the SORT of A B C (no phrase, §1985:VI.4.4.4
      *> GR8) returns CBA. Only listed places are read.
      *> §1985:XVI.2.2.4 GR1 - the clauses apply to the contained
      *> program W85SEGI too: its A > B is TRUE as well. The fixed
      *> segment 40 (between the limit 10 and 49) runs as any other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SEG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XX.
       OBJECT-COMPUTER. XX
           PROGRAM COLLATING SEQUENCE IS REV
           SEGMENT-LIMIT IS 10.
       SPECIAL-NAMES.
           ALPHABET REV IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "W85SEGWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SFILE.
       01  SREC.
           05  SKEY PIC X.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X VALUE "A".
       01  WS-B PIC X VALUE "B".
       01  RESULT-LINE PIC X(3) VALUE SPACES.
       01  IX PIC 9 VALUE 0.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 0.
       MAIN-PARA.
           IF WS-A > WS-B
               DISPLAY "OUTER A>B YES"
           ELSE
               DISPLAY "OUTER A>B NO".
           SORT SFILE ON ASCENDING KEY SKEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "OUTER SORT=" RESULT-LINE.
           PERFORM SEG-40.
           CALL "W85SEGI".
           STOP RUN.
       IN-PROC SECTION 0.
       IN-PARA.
           MOVE "A" TO SKEY.
           RELEASE SREC.
           MOVE "B" TO SKEY.
           RELEASE SREC.
           MOVE "C" TO SKEY.
           RELEASE SREC.
       OUT-PROC SECTION 0.
       OUT-PARA.
           MOVE SPACES TO RESULT-LINE.
           MOVE 0 TO IX.
           MOVE "N" TO EOF-FLAG.
           PERFORM RET-PARA UNTIL EOF-FLAG = "Y".
           GO TO OUT-EXIT.
       RET-PARA.
           RETURN SFILE AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N"
               ADD 1 TO IX
               MOVE SKEY TO RESULT-LINE (IX:1).
       OUT-EXIT.
           EXIT.
       SEG-40 SECTION 40.
       SEG-40-PARA.
           IF WS-B > WS-A
               DISPLAY "SEG40 B>A YES"
           ELSE
               DISPLAY "SEG40 B>A NO".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SEGI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-IA PIC X VALUE "A".
       01  WS-IB PIC X VALUE "B".
       PROCEDURE DIVISION.
       P-INNER.
           IF WS-IA > WS-IB
               DISPLAY "INNER A>B YES"
           ELSE
               DISPLAY "INNER A>B NO".
           EXIT PROGRAM.
       END PROGRAM W85SEGI.
       END PROGRAM W85SEG.
