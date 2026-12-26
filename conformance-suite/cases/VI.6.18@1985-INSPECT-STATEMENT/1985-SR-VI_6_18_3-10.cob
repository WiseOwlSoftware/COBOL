      *>--- conformance-case
      *> id: 1985-SR-VI_6_18_3-10
      *> rules: [1985-SR-VI.6.18.3-10]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_6_18_3-10-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.3 SR10: "The same character must not appear more
      *> than once either in literal-4 or in the data item referenced by
      *> identifier-6." The two As of literal-4 have a B between them.
      *> Fails if each character is compared with the next one only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPDUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(4) VALUE "ABCA".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT WS-X CONVERTING "ABA" TO "XYZ".
           DISPLAY WS-X.
           STOP RUN.
