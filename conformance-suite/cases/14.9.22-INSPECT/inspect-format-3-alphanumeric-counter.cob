      *>--- conformance-case
      *> id: inspect-format-3-alphanumeric-counter
      *> rules: [1985-SR-VI.6.18.3-6, 2002-SR-14.8.21.2-5,
      *>    2014-SR-14.9.21.2-5, SR-14.9.22.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: inspect-counter-and-sizes-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.3 SR6: "Identifier-2 must reference an
      *> elementary numeric data item", and SR5 of §2002:14.8.21.2,
      *> §2014:14.9.21.2 and §2023:14.9.22.3, all under FORMATS 1 AND
      *> 3. In format 3 the counter is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSSIZ01.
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
<<         INSPECT V TALLYING CT FOR ALL "A" REPLACING ALL "A" BY "C"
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
