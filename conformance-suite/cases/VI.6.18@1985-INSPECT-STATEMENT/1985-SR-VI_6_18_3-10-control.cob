      *>--- conformance-case
      *> id: 1985-SR-VI_6_18_3-10-control
      *> rules: [1985-SR-VI.6.18.3-10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-VI_6_18_3-10: no character of literal-4
      *> is in it twice. A, B and C become X, Y and Z.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPDUPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(4) VALUE "ABCA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-X CONVERTING "ABC" TO "XYZ".
           DISPLAY WS-X.
           STOP RUN.
