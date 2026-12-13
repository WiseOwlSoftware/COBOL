      *>--- conformance-case
      *> id: w85_pb7024_text_name_any_program
      *> rules: [1985-SR-X.1.3.8-L2.2, 1985-SR-X.1.3.8-p3]
      *> accept: [85]
      *> files: [W85PTXT.cpy, W85PPRC.cpy]
      *> source-format: fixed
      *>---
      *> §1985:X.1.3.8 p3 and SRL2.2 - a text-name "may be referenced by
      *> any COBOL program, provided that the compiling system supports
      *> the associated library": the outermost program and the program
      *> it contains each COPY the texts W85PTXT and W85PPRC of the one
      *> library, unqualified. Each COPY copies the text into the program
      *> that holds it (§1985:XII.2.4 GR2), so each program's own WHO is
      *> displayed and each has its own CPY-ITEM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85TXANY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY W85PTXT.
       01  WHO         PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY W85PPRC.
           DISPLAY "OUT-CPY=" CPY-ITEM.
           CALL "W85TXINN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85TXINN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY W85PTXT.
       01  WHO         PIC X(5) VALUE "INNER".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY W85PPRC.
           DISPLAY "IN-CPY=" CPY-ITEM.
           EXIT PROGRAM.
       END PROGRAM W85TXINN.
       END PROGRAM W85TXANY.
