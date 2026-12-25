      *>--- conformance-case
      *> id: occurs-depending-on-the-counter-of-a-container
      *> rules: [SR-13.18.38.3-18, 2014-SR-13.18.38.2-18,
      *>    2002-SR-13.16.36.2-17, 1985-SR-VI.5.8.3-9]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR18 asks for a data-name-1 "described in
      *> the same data division" only "If the OCCURS clause is
      *> specified in an entry subordinate to one containing the
      *> GLOBAL clause". R has no GLOBAL clause, so its table may
      *> depend on N, the global item of the program that contains
      *> this one. N is 2, so R has two characters. The end of the
      *> contained program returns to the calling one.
      *> Fails if the compiler asks for a counter of the same data
      *> division in every record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCDNGO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2 GLOBAL.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "OCDNGI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCDNGI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO R.
           DISPLAY "[" R "]".
       END PROGRAM OCDNGI.
       END PROGRAM OCDNGO.
