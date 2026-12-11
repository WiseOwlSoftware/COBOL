      *>--- conformance-case
      *> id: w85_1985-GR-XI_4_1_4-5a
      *> rules: [1985-FMT-XI.4.1.2, 1985-GR-XI.4.1.4-5]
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
      *> This test, GR5b and the general format 1985-FMT-
      *>   XI.4.1.2 (MERGE file-name-1 ON ASCENDING KEY data-
      *>   name-1 USING file-name-2 file-name-3 GIVING file-
      *>   name-4): no COLLATING SEQUENCE phrase, so the
      *>   program collating sequence (STANDARD-1, named in
      *>   the OBJECT-COMPUTER paragraph) applies. The input
      *>   files are in ascending STANDARD-1 order (0 B b and
      *>   1 A a), as the MERGE statement requires of its
      *>   inputs (§1985:XI.4.1.4 GR6: "The results of the
      *>   merge operation are undefined unless the records in
      *>   the files referenced by file-name-2 and file-name-3
      *>   are ordered as described in the ASCENDING or
      *>   DESCENDING KEY phrases associated with the MERGE
      *>   statement."), so the merged file holds 0 1 A B a b
      *>   in that order: 01ABab. A native EBCDIC order would
      *>   interleave them differently.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85MRGA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MF ASSIGN TO "w85mrga.tmp".
           SELECT F1 ASSIGN TO "w85mrga1.dat".
           SELECT F2 ASSIGN TO "w85mrga2.dat".
           SELECT F3 ASSIGN TO "w85mrga3.dat".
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
           MOVE "0" TO F1-REC.
           WRITE F1-REC.
           MOVE "B" TO F1-REC.
           WRITE F1-REC.
           MOVE "b" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "1" TO F2-REC.
           WRITE F2-REC.
           MOVE "A" TO F2-REC.
           WRITE F2-REC.
           MOVE "a" TO F2-REC.
           WRITE F2-REC.
           CLOSE F2.
           MERGE MF ON ASCENDING KEY MKEY
               USING F1 F2 GIVING F3.
           OPEN INPUT F3.
           PERFORM 6 TIMES
               ADD 1 TO IX
               READ F3 AT END MOVE "?" TO F3-REC END-READ
               MOVE F3-REC TO RESULT-LINE (IX:1)
           END-PERFORM.
           CLOSE F3.
           DISPLAY "M=" RESULT-LINE.
           STOP RUN.
