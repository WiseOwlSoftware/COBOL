      *>--- conformance-case
      *> id: perform_varying_index_by_integer
      *> rules: [SR-5.5-2, 2014-SR-5.5-2, 2002-SR-5.4-2, SR-14.9.28.3-4,
      *>    2014-SR-14.9.27.2-5, 2002-SR-14.8.27.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:5.5 SR2 a), with §2023:14.9.28.3 SR4: the literal of the
      *> BY phrase is the integer literal 2, so the index has the values
      *> 1, 3 and 5.
      *> The control of perform-varying-index-by-fraction.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PVIXINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 9 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "." TO T.
           PERFORM MARK-IT VARYING IX FROM 1 BY 2
               UNTIL IX > 6.
           DISPLAY T.
           STOP RUN.
       MARK-IT.
           MOVE "X" TO E (IX).
