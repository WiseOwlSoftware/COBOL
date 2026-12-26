      *>--- conformance-case
      *> id: inspect_formats_with_identifiers
      *> rules: [2002-FMT-14.8.21.1, 2014-FMT-14.9.21.1, FMT-14.9.22.2, 2002-GR-14.8.21.3-4, 2014-GR-14.9.21.3-5, 1985-SR-VI.6.18.3-5, 1985-GR-VI.6.18.4-4, GR-14.9.22.4-5,
      *>    1985-FMT-VI.6.18.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.2, the forms of the INSPECT statement with an
      *> identifier in each place of a literal.
      *> 1, format 3 with LEADING, AFTER and identifier-3, -4 and -5: X
      *> has ab at 1, 4 and 6, so N is 3. After the first - the two ab
      *> at the front become XY.
      *> 2, format 2: CHARACTERS before the first - and ALL after it.
      *> The first two characters become *, and each XY after - becomes
      *> ab.
      *> 3, format 2 with FIRST and BEFORE: only the first ab before the
      *> c becomes XY.
      *> 4, format 4 with identifier-6 and identifier-7: X becomes 1, Y
      *> becomes 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPIDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X  PIC X(9) VALUE "ab-ababcd".
       01  I3 PIC X(2) VALUE "ab".
       01  I4 PIC X    VALUE "-".
       01  I5 PIC X(2) VALUE "XY".
       01  I6 PIC X(2) VALUE "XY".
       01  I7 PIC X(2) VALUE "12".
       01  ST PIC X    VALUE "*".
       01  CC PIC X    VALUE "c".
       01  N  PIC 9    VALUE 0.
       01  NE PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT X TALLYING N FOR ALL I3
                     REPLACING LEADING I3 BY I5 AFTER INITIAL I4.
           MOVE N TO NE.
           DISPLAY "1 " X " " NE.
           INSPECT X REPLACING CHARACTERS BY ST BEFORE INITIAL I4
                               ALL I5 BY I3 AFTER INITIAL I4.
           DISPLAY "2 " X.
           INSPECT X REPLACING FIRST I3 BY I5 BEFORE INITIAL CC.
           DISPLAY "3 " X.
           INSPECT X CONVERTING I6 TO I7.
           DISPLAY "4 " X.
           STOP RUN.
