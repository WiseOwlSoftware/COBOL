      *>--- conformance-case
      *> id: pb5119_format3_odo_forms_1985
      *> rules: [1985-GR-VI.6.18.4-17]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB5119 review R1-1 - every FORM of a format 3 INSPECT's identifier-1 whose length depends on an OCCURS
      *> DEPENDING ON object that its own TALLYING counter changes, at COBOL-85.
      *>
      *> §1985:VI.6.18.4 GR17 (checked with scripts/spec/cite.py --check): a format 3 INSPECT "is interpreted and executed
      *> as though two successive INSPECT statements", and only "Subscripting associated with any identifier in the format 2
      *> statement is evaluated only once before executing the format 1 statement".  §1985:VI.6.18.4 GR1 sizes identifier-1
      *> as a sending item, and §1985:VI.5.8.4 GR3 a (both checked) takes "the value of the data item referenced by
      *> data-name-1 at the start of the operation", so the REPLACING statement, the second of the two, reads N at ITS
      *> start, after TALLYING raised it, and an omitted reference-modification length runs to the end of the group at
      *> that length.  (From COBOL-2002 the length is identified once: pb5119_format3_odo_forms.)
      *>
      *> Each record is read at a count that no element read exceeds (§1985:VI.5.8.4 GR2: the content above it is
      *> undefined); the elements above the first count are read only where REPLACING CHARACTERS stored them.
      *>
      *> L1 G (2:):   N = 3, G (2:) = "BA", one A: N = 4.  REPLACING: G has 4, G (2:) has 3: HAZZZ.
      *> L2 R (2:):   N = 3, R (2:) = "ABA", two A: N = 5.  REPLACING: R has 6, R (2:) has 5: HZZZZZ.
      *> L3 T2 (1:):  N = 1, T2 = "AB", one A: N = 2.  REPLACING: T2 has 4: HZZZZ.
      *> L4 G (2:2):  N = 3, G (2:2) = "BA", one A: N = 4.  REPLACING: G (2:2) alone, read at N = 3: HAZZ.
      *> L5 EG (1):   N = 1, EG (1) = "AB", one A: N = 2.  REPLACING: EG (1) alone, read at N = 1: HZZ.
      *> A compiler that keeps the first length prints other characters than Z at the end of L1, L2 and L3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5119FORMS85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9.
       01  R.
           05  H  PIC X.
           05  G.
               10  E  PIC X OCCURS 1 TO 6 TIMES DEPENDING ON N.
       01  R2.
           05  H2 PIC X.
           05  T2.
               10  EG OCCURS 1 TO 3 TIMES DEPENDING ON N.
                   15  EA PIC X.
                   15  EB PIC X.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 6 TO N. MOVE "HABABAB" TO R. MOVE 3 TO N.
           INSPECT G (2:) TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           MOVE N TO N-E
           DISPLAY "L1 " N-E.
           DISPLAY "L1 " R.
           MOVE 6 TO N.
           MOVE "HABABAB" TO R. MOVE 3 TO N.
           INSPECT R (2:) TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           MOVE N TO N-E
           DISPLAY "L2 " N-E.
           DISPLAY "L2 " R.
           MOVE 3 TO N. MOVE "HABABAB" TO R2. MOVE 1 TO N.
           INSPECT T2 (1:) TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           MOVE N TO N-E
           DISPLAY "L3 " N-E.
           DISPLAY "L3 " R2.
           MOVE 6 TO N. MOVE "HABABAB" TO R. MOVE 3 TO N.
           INSPECT G (2:2) TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           MOVE N TO N-E
           DISPLAY "L4 " N-E.
           MOVE 3 TO N. DISPLAY "L4 " R.
           MOVE 3 TO N. MOVE "HABABAB" TO R2. MOVE 1 TO N.
           INSPECT EG (1) TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           MOVE N TO N-E
           DISPLAY "L5 " N-E.
           MOVE 1 TO N. DISPLAY "L5 " R2.
           STOP RUN.
