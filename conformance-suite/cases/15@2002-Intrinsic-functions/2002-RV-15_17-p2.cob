      *>--- conformance-case
      *> id: 2002-RV-15_17-p2
      *> rules: [2002-RV-15.18-p2, 2014-RV-15.20-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type integer of DATE-TO-YYYYMMDD (§2002:15.18 p2): it stands
      *> as argument-1 of MOD, which shall be an integer. The window
      *> ends at 2052, so 85 is 1985. Of type numeric the reference in
      *> MOD is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYMD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE PIC 9(8).
       01 WS-MD   PIC 9(4).
       01  WS-DATE-E PIC ZZZZZZZ9.
       01  WS-MD-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-DATE =
               FUNCTION DATE-TO-YYYYMMDD (851003 50 2002)
           MOVE WS-DATE TO WS-DATE-E
           DISPLAY WS-DATE-E
           COMPUTE WS-MD = FUNCTION MOD
               (FUNCTION DATE-TO-YYYYMMDD (851003 50 2002) 10000)
           MOVE WS-MD TO WS-MD-E
           DISPLAY WS-MD-E
           STOP RUN.
