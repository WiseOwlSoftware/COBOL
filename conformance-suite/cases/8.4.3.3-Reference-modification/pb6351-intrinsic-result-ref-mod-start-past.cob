      *>--- conformance-case
      *> id: pb6351-intrinsic-result-ref-mod-start-past
      *> rules: [GR-8.4.3.3.4-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6351. ISO 8.4.3.3.4 GR5b: "Evaluation of
      *> leftmost-position shall result in a positive nonzero integer
      *> less than or equal to the number of positions in the data item
      *> referenced by identifier-1" (cite.py OK; 2002 and 2014 8.4.2.3.3
      *> GR5b, 1985 IV.4.3.8.4.4 GR4a). FUNCTION UPPER-CASE returns a
      *> value as long as argument-1 (15.97.1), here PIC X(10), so (20:5)
      *> starts past it; with checking off the statement is the fatal
      *> EC-BOUND-REF-MOD the compiler detects, refused (COBOL2670) as
      *> A (20:5) over the PIC X(10) item is.
      *> WHY THE LEG FAILS. A reference modifier applied to an intrinsic
      *> function result without the literal range screen accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6351SP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(10) VALUE "abcdefghij".
       01 B PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE (A) (20:5) TO B.
           STOP RUN.
