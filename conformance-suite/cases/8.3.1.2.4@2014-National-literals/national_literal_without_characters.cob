      *>--- conformance-case
      *> id: national_literal_without_characters
      *> rules: [2014-FMT-8.3.1.2.4.1]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:8.3.1.2.4.1: the characters of both formats of a national
      *> literal are optional. §2014:8.3.1.2.4.3 GR3: "If character-1 is
      *> not specified, the literal is a zero-length literal", GR4 the
      *> same for format 2. §2014:14.9.24.3 GR2: when a zero-length
      *> literal is moved to an item that has no dynamic length, it "is
      *> treated as if it were the figurative constant SPACE". Each item
      *> holds XYZ before and three spaces after.
      *> Fails if one of the four literals is refused or leaves the item
      *> as it was.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NLEMPTY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC N(3) VALUE N"XYZ".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"" TO A
           PERFORM SHOW-A
           MOVE N'' TO A
           PERFORM SHOW-A
           MOVE NX"" TO A
           PERFORM SHOW-A
           MOVE NX'' TO A
           PERFORM SHOW-A
           STOP RUN.
       SHOW-A.
           IF A = N"   " DISPLAY "SPACES"
           ELSE DISPLAY "NOT SPACES" END-IF
           MOVE N"XYZ" TO A
           IF A = N"XYZ" DISPLAY "XYZ" END-IF.
