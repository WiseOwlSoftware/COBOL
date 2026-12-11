      *>--- conformance-case
      *> id: pb6488-s2-open-extend-2002
      *> rules: [SR-14.9.27.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of pb318-open-extend-access-linage, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> ISO 1989:2023 14.9.27.3 SR2 - "The EXTEND phrase shall be specified only if the access mode of the
      *> file connector referenced by file-name-1 is sequential and the LINAGE clause is not specified in
      *> the file description entry for file-name-1." One sentence, two conjuncts: FR (ACCESS MODE IS
      *> RANDOM) violates the first and FL (a LINAGE clause) the second. Both compiled clean until
      *> kb/Work PB318; the EXTEND on the LINAGE file ran against an unmodelled page state.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2OPENEXTEND2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "pb318exr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
           SELECT FL ASSIGN TO "pb318exl.dat".
       DATA DIVISION.
       FILE SECTION.
       FD FR.
       01 FR-REC PIC X(4).
       FD FL LINAGE IS 5 LINES.
       01 FL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN EXTEND FR
           CLOSE FR
           OPEN EXTEND FL
           CLOSE FL
           STOP RUN.
