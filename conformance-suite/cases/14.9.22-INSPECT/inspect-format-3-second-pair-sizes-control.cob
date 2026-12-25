      *>--- conformance-case
      *> id: inspect-format-3-second-pair-sizes-control
      *> rules: [SR-14.9.22.3-6, 2014-SR-14.9.21.2-6,
      *>    2002-SR-14.8.21.2-6, 1985-SR-VI.6.18.3-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of inspect-format-3-second-pair-sizes: the second
      *> pair has equal sizes too. "A" stands twice in V.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSF3P2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(4) VALUE "ABBA".
       01  K PIC 9 VALUE 0.
       01  K-E PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT V TALLYING K FOR ALL "A"
               REPLACING ALL "A" BY "C" ALL "BB" BY "DE".
           MOVE K TO K-E.
           DISPLAY V " " K-E.
           STOP RUN.
