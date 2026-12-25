      *>--- conformance-case
      *> id: 2002-RV-15_51-T1_5
      *> rules: [2002-RV-15.78.3-3, 2014-RV-15.90.3-5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> UPPER-CASE of three national letters returns three characters
      *> (§2002:15.78.3 RV3): the correspondence of the letters is one
      *> to one, so the length is that of the argument. A length
      *> counted in bytes is greater.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-L PIC 9.
       01  WS-L-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH (FUNCTION UPPER-CASE (N"abc"))
               TO WS-L
           MOVE WS-L TO WS-L-E
           DISPLAY WS-L-E
           STOP RUN.
