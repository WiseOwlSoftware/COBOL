*>--- conformance-case
*> id: redefines_unnamed_and_filler_subject
*> rules: [FMT-13.18.44.2, 2002-FMT-13.16.42.1, 2014-FMT-13.18.44.1,
*>    SR-13.18.44.3-1, 2014-SR-13.18.44.2-1, 2002-SR-13.16.42.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> 13.18.44.2: level-number [ entry-name-clause ] REDEFINES data-name-2. The entry name may be a data-name, FILLER or
*> absent.
*> Fails if FILLER or no entry-name is refused before REDEFINES.
IDENTIFICATION DIVISION.
PROGRAM-ID. REDUNN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XX PIC X(4) VALUE "WXYZ".
01 Y REDEFINES XX.
   02 PIC X(2).
   02 YB PIC X(2).
01 REDEFINES XX.
   02 YC PIC X.
   02 PIC X(3).
01 FILLER REDEFINES XX.
   02 PIC X.
   02 YD PIC X(2).
PROCEDURE DIVISION.
    DISPLAY YB YC YD
    MOVE "a" TO YC MOVE "bc" TO YD
    DISPLAY XX
    STOP RUN.
