      *>--- conformance-case
      *> id: 2002-RV-15_35-p2
      *> rules: [2002-RV-15.36-p2, 2014-RV-15.42-p2, 2002-RV-15.17.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type integer of INTEGER-OF-DATE (§2002:15.36 p2): it stands as
      *> argument-1 of DATE-OF-INTEGER and of MOD, which shall be
      *> integers. Of type numeric both references are refused.
      *> DATE-OF-INTEGER of its value is the same date again, a leap
      *> day (§2002:15.17.3 RV1); 16010108 is day 8, and 8 mod 7 is 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1535.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9(8).
       01 N PIC 9(8).
       01  D-E PIC ZZZZZZZ9.
       01  N-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DATE-OF-INTEGER
                (FUNCTION INTEGER-OF-DATE (20000229)) TO D
           MOVE D TO D-E
           DISPLAY D-E
           MOVE FUNCTION MOD
                (FUNCTION INTEGER-OF-DATE (16010108) 7) TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
