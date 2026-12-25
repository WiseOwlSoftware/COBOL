      *>--- conformance-case
      *> id: picture-editing-without-is-and-positive-first
      *> rules: [FMT-13.18.40.2, SR-13.18.40.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.2: the word IS before literal-1, literal-2 and
      *> literal-3 is optional, and the NEGATIVE and the POSITIVE
      *> phrases may be written in any order (choice indicators,
      *> §2023:5.2.6.4). §2023:13.18.40.3 SR12b: with the FOR phrase the
      *> character-string may have the symbol Z.
      *> E1 has T for a colon. E2 has POSITIVE before NEGATIVE. E3 has Z
      *> and a sign after the last digit, spaces for a positive value
      *> (SR12c).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICEDNOI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC 99T99 EDITING T ":".
       01  E2 PIC L99 EDITING L FOR POSITIVE "+" NEGATIVE "-".
       01  E3 PIC ZZ9L EDITING L FOR NEGATIVE "-".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1234 TO E1
           DISPLAY "[" E1 "]"
           MOVE 12 TO E2
           MOVE 5 TO E3
           DISPLAY "[" E2 "] [" E3 "]"
           MOVE -12 TO E2
           MOVE -5 TO E3
           DISPLAY "[" E2 "] [" E3 "]"
           STOP RUN.
