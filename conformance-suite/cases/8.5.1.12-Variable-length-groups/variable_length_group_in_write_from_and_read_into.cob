      *>--- conformance-case
      *> id: variable_length_group_in_write_from_and_read_into
      *> rules: [SR-8.5.1.12.1-p2, 2014-GR-8.5.1.9-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:8.5.1.9 p2 (§2023:8.5.1.12.1 p2, with "may not" for
      *> "cannot"): a variable-length group "cannot undergo a
      *> comparison or a move operation, in either direction,
      *> explicitly or otherwise, unless the other operand is a
      *> compatible group." WRITE FROM and READ INTO move their operand
      *> implicitly. G2 is a variable-length group and the record FR a
      *> group of two characters. The table T2 begins after the last
      *> character of FR, so the two groups are compatible, and both
      *> statements are legal: FR takes X2, and X2 takes the record
      *> that was read.
      *> The control of the refusals of the two statements with an
      *> operand that is no compatible group. Fails if every
      *> variable-length group is refused in the FROM or the INTO
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VGRDWR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "vgrdwr.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR.
          05 FX PIC X(2).
       WORKING-STORAGE SECTION.
       01 G2.
          05 X2 PIC X(2) VALUE "AB".
          05 T2 PIC X OCCURS DYNAMIC CAPACITY IN C2 FROM 1.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "C" TO T2 (1)
           OPEN OUTPUT F
           WRITE FR FROM G2
           CLOSE F
           MOVE "??" TO X2
           OPEN INPUT F
           READ F INTO G2
               AT END DISPLAY "AT END"
           END-READ
           DISPLAY "[" X2 "]"
           CLOSE F
           STOP RUN.
