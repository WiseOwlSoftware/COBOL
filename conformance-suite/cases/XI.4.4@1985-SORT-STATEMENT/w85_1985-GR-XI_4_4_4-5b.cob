      *>--- conformance-case
      *> id: w85_1985-GR-XI_4_4_4-5b
      *> rules: [1985-GR-XI.4.4.4-5]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.4 GR5 (THE SORT STATEMENT): "The
      *>   collating sequence that applies to the comparison
      *>   of the nonnumeric key data items specified is
      *>   determined at the beginning of the execution of the
      *>   SORT statement in the following order of
      *>   precedence:" a. "First, the collating sequence
      *>   established by the COLLATING SEQUENCE phrase, if
      *>   specified, in the SORT statement." b. "Second, the
      *>   collating sequence established as the program
      *>   collating sequence."
      *> The only sequence a portable program can fix for
      *>   every character is STANDARD-1 or STANDARD-2
      *>   (§1985:VI.4.5.4 GR4a: "the character code set or
      *>   collating sequence identified is that defined in
      *>   American National Standard X3.4-1977"): the 7-bit
      *>   code, whose ascending order is digits, then upper
      *>   case, then lower case. The native sequence of an
      *>   EBCDIC machine orders them lower case, upper case,
      *>   digits, so a SORT that read the native sequence
      *>   would return a different order.
      *> This test, GR5a: the program collating sequence is
      *>   the literal alphabet LITSEQ, a < B < 1
      *>   (§1985:VI.4.5.4 GR4d: "The order in which the
      *>   literals appear in the ALPHABET clause specifies,
      *>   in ascending sequence, the ordinal number of the
      *>   character within the collating sequence being
      *>   specified."), but the SORT names the STANDARD-1
      *>   alphabet in its COLLATING SEQUENCE phrase, which
      *>   takes precedence (GR5a over GR5b). Keys 1 B a
      *>   ascend by the code values 1 < B < a: 1Ba. Were the
      *>   program collating sequence applied the result would
      *>   be aB1, and the test fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SRT5B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS LITSEQ.
       SPECIAL-NAMES.
           ALPHABET LITSEQ IS "a" "B" "1"
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "w85srt5b.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SFILE.
       01  SREC.
           05  SKEY PIC X.
       WORKING-STORAGE SECTION.
       01  RESULT-LINE PIC X(6) VALUE SPACES.
       01  IX PIC 9 VALUE 0.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SORT SFILE ON ASCENDING KEY SKEY
               COLLATING SEQUENCE IS ISO-SEQ
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "T=" RESULT-LINE.
           STOP RUN.
       IN-PROC SECTION.
       IN-PARA.
           MOVE "1" TO SKEY.
           RELEASE SREC.
           MOVE "B" TO SKEY.
           RELEASE SREC.
           MOVE "a" TO SKEY.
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
