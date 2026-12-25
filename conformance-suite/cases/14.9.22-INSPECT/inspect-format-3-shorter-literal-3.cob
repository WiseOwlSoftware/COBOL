      *>--- conformance-case
      *> id: inspect-format-3-shorter-literal-3
      *> rules: [1985-SR-VI.6.18.3-7, 2002-SR-14.8.21.2-6,
      *>    2014-SR-14.9.21.2-6, SR-14.9.22.3-6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: inspect-counter-and-sizes-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.3 SR7, and SR6 of §2002:14.8.21.2,
      *> §2014:14.9.21.2 and §2023:14.9.22.3, all under FORMATS 2 AND
      *> 3: literal-3 has the size of literal-1. In format 3 literal-1
      *> is two characters long and literal-3 one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSSIZ03.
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
<<         INSPECT V TALLYING K FOR ALL "A" REPLACING ALL "AB" BY "C"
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
