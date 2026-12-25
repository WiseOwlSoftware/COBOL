      *>--- conformance-case
      *> id: inspect-format-3-characters-by-two-characters
      *> rules: [1985-SR-VI.6.18.3-8, 2002-SR-14.8.21.2-7,
      *>    2014-SR-14.9.21.2-7, SR-14.9.22.3-7]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: inspect-counter-and-sizes-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.3 SR8, and SR7 of §2002:14.8.21.2,
      *> §2014:14.9.21.2 and §2023:14.9.22.3, all under FORMATS 2 AND
      *> 3: with CHARACTERS, literal-3 is one character in length. In
      *> format 3 it is two characters long.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSSIZ05.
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
<<         INSPECT V TALLYING K FOR ALL "A" REPLACING CHARACTERS BY "ZZ"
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
