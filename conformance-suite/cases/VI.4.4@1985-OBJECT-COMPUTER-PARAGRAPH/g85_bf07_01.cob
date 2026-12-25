      *>--- conformance-case
      *> id: g85_bf07_01
      *> rules: [1985-GR-VI.4.4.4-6]
      *> accept: [85, 2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.4.4.4 GR6: "If the PROGRAM COLLATING SEQUENCE clause
      *> is not specified, the program collating sequence is the native
      *> collating sequence."
      *> G85BF0701 has the OBJECT-COMPUTER paragraph without the clause.
      *> G85BF07N names it with NAT, the "native collating sequence"
      *> (§1985:VI.4.5.4 GR4b). Which characters come first is the
      *> implementor's, so no order is shown, only that the two programs
      *> agree.
      *> RELATIONS (GR7a): each program evaluates the same six relations
      *> and notes T or F. In a sequence by culture a < B, b > A and
      *> a < Z; ASCII has the first and the third the other way, EBCDIC
      *> the second. The other relations tell a digit from a letter and
      *> the two cases of a letter.
      *> SORT (GR8, §1985:XI.4.4.4 GR5): a SORT without the COLLATING
      *> SEQUENCE phrase orders its keys by the program collating
      *> sequence, one with the phrase by NAT; the two orders agree.
      *> Fails if the default is another sequence than the native one:
      *> one that orders letters by culture or without regard to case.
      *> Not cleared: the lint refuses each relation and sort by the
      *> native sequence, and does not see that only their agreement
      *> with NAT is shown. w85_pb7024_native_sequence_figuratives has
      *> the ends of the sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0701.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       SPECIAL-NAMES.
           ALPHABET NAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "BF0701WK".
       DATA DIVISION.
       FILE SECTION.
       SD  SFILE.
       01  SREC.
           05  SKEY PIC X.
       WORKING-STORAGE SECTION.
       01  LETTERS.
           05  C-LOW-A PIC X VALUE "a".
           05  C-LOW-B PIC X VALUE "b".
           05  C-UP-A PIC X VALUE "A".
           05  C-UP-B PIC X VALUE "B".
           05  C-UP-Z PIC X VALUE "Z".
           05  C-ZERO PIC X VALUE "0".
       01  R1 PIC X(6) VALUE ALL "F".
       01  R2 PIC X(6) VALUE SPACES.
       01  RESULT-LINE PIC X(6) VALUE SPACES.
       01  FIRST-LINE PIC X(6) VALUE SPACES.
       01  IX PIC 9 VALUE 0.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           IF C-LOW-A > C-UP-B MOVE "T" TO R1 (1:1).
           IF C-LOW-B > C-UP-A MOVE "T" TO R1 (2:1).
           IF C-LOW-A > C-UP-Z MOVE "T" TO R1 (3:1).
           IF C-ZERO < C-UP-A MOVE "T" TO R1 (4:1).
           IF C-LOW-A > C-UP-A MOVE "T" TO R1 (5:1).
           IF C-LOW-A = C-UP-A MOVE "T" TO R1 (6:1).
           CALL "G85BF07N" USING LETTERS R2.
           IF R1 = R2 DISPLAY "RELATIONS SAME"
           ELSE DISPLAY "RELATIONS DIFFER".
           SORT SFILE ON ASCENDING KEY SKEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           MOVE RESULT-LINE TO FIRST-LINE.
           IF IX = 6 DISPLAY "SIX RETURNED".
           SORT SFILE ON ASCENDING KEY SKEY
               COLLATING SEQUENCE IS NAT
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           IF RESULT-LINE = FIRST-LINE DISPLAY "SORT SAME"
           ELSE DISPLAY "SORT DIFFERS".
           STOP RUN.
       IN-PROC SECTION.
       IN-PARA.
           MOVE C-LOW-A TO SKEY.
           RELEASE SREC.
           MOVE C-UP-B TO SKEY.
           RELEASE SREC.
           MOVE C-ZERO TO SKEY.
           RELEASE SREC.
           MOVE C-LOW-B TO SKEY.
           RELEASE SREC.
           MOVE C-UP-Z TO SKEY.
           RELEASE SREC.
           MOVE C-UP-A TO SKEY.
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
       END PROGRAM G85BF0701.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF07N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS NAT.
       SPECIAL-NAMES.
           ALPHABET NAT IS NATIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LETTERS.
           05  C-LOW-A PIC X.
           05  C-LOW-B PIC X.
           05  C-UP-A PIC X.
           05  C-UP-B PIC X.
           05  C-UP-Z PIC X.
           05  C-ZERO PIC X.
       01  R2 PIC X(6).
       PROCEDURE DIVISION USING LETTERS R2.
       SUB-PARA.
           MOVE ALL "F" TO R2.
           IF C-LOW-A > C-UP-B MOVE "T" TO R2 (1:1).
           IF C-LOW-B > C-UP-A MOVE "T" TO R2 (2:1).
           IF C-LOW-A > C-UP-Z MOVE "T" TO R2 (3:1).
           IF C-ZERO < C-UP-A MOVE "T" TO R2 (4:1).
           IF C-LOW-A > C-UP-A MOVE "T" TO R2 (5:1).
           IF C-LOW-A = C-UP-A MOVE "T" TO R2 (6:1).
           EXIT PROGRAM.
       END PROGRAM G85BF07N.
