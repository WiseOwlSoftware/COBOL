      *>--- conformance-case
      *> id: counter-within-an-external-or-a-global-record-85
      *> rules: [1985-SR-VI.5.8.3-8, 1985-SR-VI.5.8.3-9,
      *>    2002-SR-13.16.36.2-17, 2014-SR-13.18.38.2-18,
      *>    SR-13.18.38.3-18, 2002-SR-13.16.36.2-19,
      *>    2014-SR-13.18.38.2-21, SR-13.18.38.3-21]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.3 SR8: the data-name-1 of a table in an external
      *> record "must reference a data item possessing the external
      *> attribute". §1985:VI.5.8.3 SR9: that of a table under a GLOBAL
      *> clause "must be a global name". NE and NG have no such clause
      *> of their own: NE is subordinate to the external record CE, and
      *> NG to the global record CG, and so they have the attribute.
      *> Each record gets three characters at the count 3; at the count
      *> 2 it has two of them.
      *> Fails if the compiler looks for the EXTERNAL or the GLOBAL
      *> clause in the entry of the counter only and refuses the table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006OD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CE EXTERNAL.
           05  NE PIC 9.
       01  RE EXTERNAL.
           05  TE PIC X OCCURS 1 TO 3 TIMES DEPENDING ON NE.
       01  CG GLOBAL.
           05  NG PIC 9.
       01  RG GLOBAL.
           05  TG PIC X OCCURS 1 TO 3 TIMES DEPENDING ON NG.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 3 TO NE NG.
           MOVE "ABC" TO RE.
           MOVE "XYZ" TO RG.
           DISPLAY "[" RE "][" RG "]".
           MOVE 2 TO NE NG.
           DISPLAY "[" RE "][" RG "]".
           STOP RUN.
