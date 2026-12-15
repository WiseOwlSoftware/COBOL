      *>--- conformance-case
      *> id: w85_1985-GR-XI_4_4_4-5a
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
      *> This test, GR5b: no COLLATING SEQUENCE phrase, so the
      *>   program collating sequence (STANDARD-1, named in
      *>   the OBJECT-COMPUTER paragraph) applies. Keys
      *>   released b 1 A a 0 B ascend (§1985:XI.4.4.4 GR2a:
      *>   "When the ASCENDING phrase is specified, the sorted
      *>   sequence will be from the lowest value") by the
      *>   code values 0 < 1 < A < B < a < b: 01ABab. It fails
      *>   when the sequence the SORT reads is the native one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SRT5A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "w85srt5a.tmp".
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
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "T=" RESULT-LINE.
           STOP RUN.
       IN-PROC SECTION.
       IN-PARA.
           MOVE "b" TO SKEY.
           RELEASE SREC.
           MOVE "1" TO SKEY.
           RELEASE SREC.
           MOVE "A" TO SKEY.
           RELEASE SREC.
           MOVE "a" TO SKEY.
           RELEASE SREC.
           MOVE "0" TO SKEY.
           RELEASE SREC.
           MOVE "B" TO SKEY.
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
