      *>--- conformance-case
      *> id: w85_pb7024_program_collating_sequence
      *> rules: [1985-GR-VI.4.4.4-2, 1985-GR-VI.4.4.4-5, 1985-GR-VI.4.4.4-7, 1985-GR-VI.4.4.4-8, 1985-SR-VI.4.5.3-3, 1985-SR-VI.4.5.3-4, 1985-SR-VI.4.5.3-6, 1985-GR-VI.4.5.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024: the portable witness of the program collating
      *> sequence. Every line reads only places an ALPHABET literal
      *> phrase fixes, so no native collating sequence changes them.
      *> §1985:VI.4.4.4 GR5 - PROGRAM COLLATING SEQUENCE IS REV makes
      *>   REV the program collating sequence. §1985:VI.4.5.4 GR4d:
      *>   REV IS "Z" "B" "A" "K" ALSO "Q" "M" puts Z at 1, B 2, A 3,
      *>   K and Q (ALSO) both at 4, M 5; "Any characters within the
      *>   native collating sequence, which are not explicitly
      *>   specified in the literal phrase, assume a position ...
      *>   greater than any of the explicitly specified characters",
      *>   so C and D follow M (their order among themselves is the
      *>   native one and no line reads it).
      *> §1985:VI.4.5.3 SR3, SR4b - each character once; the ALSO
      *>   and THRU literals one character each.
      *> §1985:VI.4.4.4 GR7 - that sequence decides
      *>   (a) relation conditions: A>B, Z<A, Q>A, M>Q, D>M are TRUE
      *>       and K=Q is TRUE (one place, and "a comparison is made
      *>       with respect to a specified collating sequence of
      *>       characters", §1985:VI.6.3.1.1.2);
      *>   (b) the condition-name AC-RANGE VALUE "A" THRU "C"
      *>       (A at 3 lies below C): B (2) and Z (1) are outside,
      *>       K (4) and C are inside;
      *>   (c) the CONTROL clause's comparison: WS-CTL from K to Q
      *>       is no control break (K = Q), Q to Z is one, and
      *>       TERMINATE presents the control footing once more.
      *> §1985:VI.4.4.4 GR8 - SORT with no COLLATING SEQUENCE phrase
      *>   orders the keys M A Z B by REV: ZBAM. With the phrase the
      *>   phrase's alphabet wins: FWD IS "A" "B" "Z" gives ABZ and M
      *>   (the one unlisted key) last: ABZM.
      *> §1985:VI.4.5.3 SR6 - THRU and THROUGH are equivalent: T1 IS
      *>   "D" THRU "B" and T2 IS "D" THROUGH "B" each put D first and
      *>   B last of the range (GR4d 5, a descending range allowed);
      *>   the keys B D sort DB under both. Only the range's ends are
      *>   read, and each alphabet lists nothing else, so no native
      *>   character between D and B can repeat a listed one.
      *> §1985:VI.4.4.4 GR2 - the contained program W85PCSI has no
      *>   OBJECT-COMPUTER paragraph; REV applies to it as well.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PCS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XX.
       OBJECT-COMPUTER. XX
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" "B" "A" "K" ALSO "Q" "M"
           ALPHABET FWD IS "A" "B" "Z"
           ALPHABET T1 IS "D" THRU "B"
           ALPHABET T2 IS "D" THROUGH "B".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "W85PCSWK".
           SELECT C-RPT-FILE ASSIGN TO "W85PCSRP".
       DATA DIVISION.
       FILE SECTION.
       SD  SFILE.
       01  SREC.
           05  SKEY PIC X.
       FD  C-RPT-FILE
           REPORT IS C-RPT.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X VALUE "A".
       01  WS-B PIC X VALUE "B".
       01  WS-D PIC X VALUE "D".
       01  WS-K PIC X VALUE "K".
       01  WS-M PIC X VALUE "M".
       01  WS-Q PIC X VALUE "Q".
       01  WS-Z PIC X VALUE "Z".
       01  WS-L PIC X VALUE SPACE.
           88  AC-RANGE VALUE "A" THRU "C".
       01  WS-CTL PIC X VALUE SPACE.
       01  RESULT-LINE PIC X(4) VALUE SPACES.
       01  IX PIC 9 VALUE 0.
       01  EOF-FLAG PIC X VALUE "N".
       01  IN-SET PIC X VALUE "1".
       REPORT SECTION.
       RD  C-RPT
           CONTROL IS WS-CTL
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 15.
       01  C-DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X SOURCE WS-CTL.
       01  C-CF TYPE IS CONTROL FOOTING WS-CTL
               LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X(5) VALUE "BREAK".
       PROCEDURE DIVISION.
       DECLARATIVES.
       C-USE SECTION.
           USE BEFORE REPORTING C-CF.
       C-USE-P.
           DISPLAY "C CF".
       END DECLARATIVES.
       P-MAIN SECTION.
       P-MAIN-P.
           IF WS-A > WS-B
               DISPLAY "REL A>B YES"
           ELSE
               DISPLAY "REL A>B NO".
           IF WS-Z < WS-A
               DISPLAY "REL Z<A YES"
           ELSE
               DISPLAY "REL Z<A NO".
           IF WS-Q > WS-A
               DISPLAY "REL Q>A YES"
           ELSE
               DISPLAY "REL Q>A NO".
           IF WS-M > WS-Q
               DISPLAY "REL M>Q YES"
           ELSE
               DISPLAY "REL M>Q NO".
           IF WS-D > WS-M
               DISPLAY "REL D>M YES"
           ELSE
               DISPLAY "REL D>M NO".
           IF WS-K = WS-Q
               DISPLAY "REL K=Q YES"
           ELSE
               DISPLAY "REL K=Q NO".
           MOVE "B" TO WS-L.
           PERFORM P-RANGE.
           MOVE "Z" TO WS-L.
           PERFORM P-RANGE.
           MOVE "K" TO WS-L.
           PERFORM P-RANGE.
           MOVE "C" TO WS-L.
           PERFORM P-RANGE.
           MOVE "1" TO IN-SET.
           SORT SFILE ON ASCENDING KEY SKEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "SORT PROGRAM=" RESULT-LINE.
           SORT SFILE ON ASCENDING KEY SKEY
               COLLATING SEQUENCE IS FWD
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "SORT FWD=" RESULT-LINE.
           MOVE "2" TO IN-SET.
           SORT SFILE ON ASCENDING KEY SKEY
               COLLATING SEQUENCE IS T1
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "SORT THRU=" RESULT-LINE.
           SORT SFILE ON ASCENDING KEY SKEY
               COLLATING SEQUENCE IS T2
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "SORT THROUGH=" RESULT-LINE.
           OPEN OUTPUT C-RPT-FILE.
           INITIATE C-RPT.
           MOVE "K" TO WS-CTL.
           DISPLAY "C GEN K".
           GENERATE C-DET.
           MOVE "Q" TO WS-CTL.
           DISPLAY "C GEN Q".
           GENERATE C-DET.
           MOVE "Z" TO WS-CTL.
           DISPLAY "C GEN Z".
           GENERATE C-DET.
           DISPLAY "C TERMINATE".
           TERMINATE C-RPT.
           CLOSE C-RPT-FILE.
           CALL "W85PCSI".
           STOP RUN.
       P-RANGE.
           IF AC-RANGE
               DISPLAY "COND " WS-L " IN A-C YES"
           ELSE
               DISPLAY "COND " WS-L " IN A-C NO".
       IN-PROC SECTION.
       IN-PARA.
           IF IN-SET = "1"
               MOVE "M" TO SKEY
               RELEASE SREC
               MOVE "A" TO SKEY
               RELEASE SREC
               MOVE "Z" TO SKEY
               RELEASE SREC
               MOVE "B" TO SKEY
               RELEASE SREC
           ELSE
               MOVE "B" TO SKEY
               RELEASE SREC
               MOVE "D" TO SKEY
               RELEASE SREC.
       OUT-PROC SECTION.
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
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PCSI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-IA PIC X VALUE "A".
       01  WS-IB PIC X VALUE "B".
       01  WS-IK PIC X VALUE "K".
       01  WS-IQ PIC X VALUE "Q".
       01  WS-M PIC X VALUE SPACE.
           88  AC-RANGE-I VALUE "A" THRU "C".
       PROCEDURE DIVISION.
       P-INNER.
           IF WS-IA > WS-IB
               DISPLAY "INNER A>B YES"
           ELSE
               DISPLAY "INNER A>B NO".
           IF WS-IK = WS-IQ
               DISPLAY "INNER K=Q YES"
           ELSE
               DISPLAY "INNER K=Q NO".
           MOVE "B" TO WS-M.
           IF AC-RANGE-I
               DISPLAY "INNER B IN A-C YES"
           ELSE
               DISPLAY "INNER B IN A-C NO".
           EXIT PROGRAM.
       END PROGRAM W85PCSI.
       END PROGRAM W85PCS.
