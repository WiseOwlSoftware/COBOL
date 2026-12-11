      *>--- conformance-case
      *> id: w85_1985-GR-XI_4_1_4-5b
      *> rules: [1985-GR-XI.4.1.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.4 GR5 (THE MERGE STATEMENT): "The
      *>   collating sequence that applies to the comparison
      *>   of the nonnumeric key data items specified is
      *>   determined at the beginning of the execution of the
      *>   MERGE statement in the following order of
      *>   precedence:" a. "First, the collating sequence
      *>   established by the COLLATING SEQUENCE phrase, if
      *>   specified, in that MERGE statement." b. "Second,
      *>   the collating sequence established as the program
      *>   collating sequence."
      *> The only sequence a portable program can fix for
      *>   every character is STANDARD-1 or STANDARD-2
      *>   (§1985:VI.4.5.4 GR4a: "the character code set or
      *>   collating sequence identified is that defined in
      *>   American National Standard X3.4-1977"): the 7-bit
      *>   code, whose ascending order is digits, then upper
      *>   case, then lower case. The native sequence of an
      *>   EBCDIC machine orders them lower case, upper case,
      *>   digits, so a MERGE that read the native sequence
      *>   would return a different order.
      *> This test, GR5a: the program collating sequence is
      *>   the literal alphabet LITSEQ, a < B < 1
      *>   (§1985:VI.4.5.4 GR4d: "The order in which the
      *>   literals appear in the ALPHABET clause specifies,
      *>   in ascending sequence, the ordinal number of the
      *>   character within the collating sequence being
      *>   specified."), but the MERGE names the STANDARD-1
      *>   alphabet in its COLLATING SEQUENCE phrase, which
      *>   takes precedence (GR5a over GR5b). The input files
      *>   are in STANDARD-1 order (1 a and B), so the merged
      *>   file holds 1 B a: 1Ba. Were the program collating
      *>   sequence applied, the result would be aB1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85MRGB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS LITSEQ.
       SPECIAL-NAMES.
           ALPHABET LITSEQ IS "a" "B" "1"
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MF ASSIGN TO "w85mrgb.tmp".
           SELECT F1 ASSIGN TO "w85mrgb1.dat".
           SELECT F2 ASSIGN TO "w85mrgb2.dat".
           SELECT F3 ASSIGN TO "w85mrgb3.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  MF.
       01  MREC.
           05  MKEY PIC X.
       FD  F1.
       01  F1-REC PIC X.
       FD  F2.
       01  F2-REC PIC X.
       FD  F3.
       01  F3-REC PIC X.
       WORKING-STORAGE SECTION.
       01  RESULT-LINE PIC X(6) VALUE SPACES.
       01  IX PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "1" TO F1-REC.
           WRITE F1-REC.
           MOVE "a" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "B" TO F2-REC.
           WRITE F2-REC.
           CLOSE F2.
           MERGE MF ON ASCENDING KEY MKEY
               COLLATING SEQUENCE IS ISO-SEQ
               USING F1 F2 GIVING F3.
           OPEN INPUT F3.
           PERFORM 3 TIMES
               ADD 1 TO IX
               READ F3 AT END MOVE "?" TO F3-REC END-READ
               MOVE F3-REC TO RESULT-LINE (IX:1)
           END-PERFORM.
           CLOSE F3.
           DISPLAY "M=" RESULT-LINE.
           STOP RUN.
