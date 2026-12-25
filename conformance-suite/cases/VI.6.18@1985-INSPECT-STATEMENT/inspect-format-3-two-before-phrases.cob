      *>--- conformance-case
      *> id: inspect-format-3-two-before-phrases
      *> rules: [1985-SR-VI.6.18.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: inspect-counter-and-sizes-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.3 SR4, under ALL FORMATS: "No more than one
      *> BEFORE phrase and one AFTER phrase can be specified for any
      *> one ALL, LEADING, CHARACTERS, FIRST, or CONVERTING phrase". In
      *> format 3 the ALL phrase of REPLACING has two BEFORE phrases.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSSIZ07.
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
<<             REPLACING ALL "A" BY "C" BEFORE "B" BEFORE "Z".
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
