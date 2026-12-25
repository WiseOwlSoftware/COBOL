      *>--- conformance-case
      *> id: 2002-RV-15_18-p2
      *> rules: [2002-RV-15.17-p2, 2014-RV-15.19-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type integer of DATE-OF-INTEGER (§2002:15.17 p2): it stands as
      *> argument-1 of MOD, which shall be an integer. Day 1 is
      *> 16010101. Of type numeric the reference is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC 9(8).
       01  D1-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE D1 = FUNCTION MOD(
               FUNCTION DATE-OF-INTEGER(1), 100000)
           MOVE D1 TO D1-E
           DISPLAY D1-E
           STOP RUN.
