      *>--- conformance-case
      *> id: 2002-SR-14_8_21_2-4
      *> rules: [2002-SR-14.8.21.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.2 SR4: when identifier-1 or any operand
      *> "references an elementary data item or literal of class
      *> boolean or national, then all shall reference a data item or
      *> literal of class boolean or national, respectively." Every
      *> operand of the first two statements is national and every
      *> operand of the last two boolean, items and literals mixed.
      *> N"ABACAD" holds three As, two of them before the C; B"1101"
      *> holds three ones, one of them after the first zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(6) VALUE N"ABACAD".
       01 WS-NA PIC N(1) VALUE N"A".
       01 WS-B PIC 1(4) VALUE B"1101".
       01 WS-B0 PIC 1(1) VALUE B"0".
       01 C1 PIC 9 VALUE 0.
       01 C2 PIC 9 VALUE 0.
       01 C3 PIC 9 VALUE 0.
       01 C4 PIC 9 VALUE 0.
       01 E1 PIC X.
       01 E2 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-N TALLYING C1 FOR ALL WS-NA
           INSPECT WS-N TALLYING C2 FOR ALL WS-NA BEFORE INITIAL N"C"
           MOVE C1 TO E1
           MOVE C2 TO E2
           DISPLAY "NATIONAL " E1 " " E2
           INSPECT WS-B TALLYING C3 FOR ALL B"1"
           INSPECT WS-B TALLYING C4 FOR ALL B"1" AFTER INITIAL WS-B0
           MOVE C3 TO E1
           MOVE C4 TO E2
           DISPLAY "BOOLEAN " E1 " " E2
           STOP RUN.
