      *>--- conformance-case
      *> id: 2002-GR-8_5_2_6-2-legal
      *> rules: [2002-GR-8.5.2.6-2, 2014-GR-8.5.2.7-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.2.6 GR2 (Class and category of data items and
      *> literals): "An index function" is a data item of category
      *> index. MAX of index data items is one (2002:15.47, function
      *> type Index), so SET takes it as an index data item, and the
      *> index-name IX is positioned at occurrence 3, then at
      *> occurrence 5: the arguments of each reference are equal, for
      *> which value is the greater is the implementor's
      *> (2002:13.16.58.3 GR9). The function is not a user-defined one that
      *> returns an index data item: 2002:13.16.58.2 SR9 forbids that
      *> (kb/Work PB7882).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-DATA VALUE "ABCDE".
           05  T-ENT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  D1  USAGE INDEX.
       01  D2  USAGE INDEX.
       PROCEDURE DIVISION.
           SET IX TO 3
           SET D1 TO IX
           SET IX TO 2
           SET IX TO FUNCTION MAX(D1 D1)
           DISPLAY T-ENT(IX)
           SET IX TO 5
           SET D2 TO IX
           SET IX TO 2
           SET IX TO FUNCTION MAX(D2 D2)
           DISPLAY T-ENT(IX)
           STOP RUN.
       END PROGRAM MAINP.
