      *>--- conformance-case
      *> id: inspect-counter-and-sizes-control
      *> rules: [1985-SR-VI.6.18.3-6, 2002-SR-14.8.21.2-5,
      *>    2014-SR-14.9.21.2-5, SR-14.9.22.3-5, 1985-SR-VI.6.18.3-7,
      *>    2002-SR-14.8.21.2-6, 2014-SR-14.9.21.2-6, SR-14.9.22.3-6,
      *>    1985-SR-VI.6.18.3-8, 2002-SR-14.8.21.2-7,
      *>    2014-SR-14.9.21.2-7, SR-14.9.22.3-7, 1985-SR-VI.6.18.3-9,
      *>    2002-SR-14.8.21.2-9, 2014-SR-14.9.21.2-9, SR-14.9.22.3-9,
      *>    1985-SR-VI.6.18.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of the tests inspect-format-3-...,
      *> inspect-group-counter, inspect-replacing-by-longer-literal and
      *> inspect-converting-to-longer-literal: the same program with
      *> the violation removed.
      *> V is ABAB before each statement, with two A. Format 3 counts
      *> them and makes CDCD of the two AB; then it counts them and
      *> makes ZZZZ; then it counts them and replaces the A before the
      *> first B only: CBAB. Format 2 and format 4 make CBCB. Format 1
      *> counts them in GN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSSIZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(4) VALUE "ABAB".
       01  K PIC 9 VALUE 0.
       01  CT PIC X(3) VALUE "000".
       01  GC.
           05  GN PIC 9(3) VALUE 0.
       01  KE PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT V TALLYING K FOR ALL "A" REPLACING ALL "AB" BY "CD"
           MOVE K TO KE.
           DISPLAY V " " KE.
           MOVE "ABAB" TO V.
           MOVE 0 TO K.
           INSPECT V TALLYING K FOR ALL "A" REPLACING CHARACTERS BY "Z"
           MOVE K TO KE.
           DISPLAY V " " KE.
           MOVE "ABAB" TO V.
           MOVE 0 TO K.
           INSPECT V TALLYING K FOR ALL "A"
               REPLACING ALL "A" BY "C" BEFORE "B".
           MOVE K TO KE.
           DISPLAY V " " KE.
           MOVE "ABAB" TO V.
           INSPECT V REPLACING ALL "A" BY "C".
           DISPLAY V.
           MOVE "ABAB" TO V.
           INSPECT V CONVERTING "A" TO "C".
           DISPLAY V.
           MOVE "ABAB" TO V.
           INSPECT V TALLYING GN FOR ALL "A".
           DISPLAY GC.
           STOP RUN.
